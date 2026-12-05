// Family invites (Spark: no Cloud Function adds people to a profile).
//
// The owner creates invites/{code}; anyone who knows the code accepts it with
// ONE batch of three writes (invite -> accepted, inviteClaims/{uid}, the
// profile gains the person). These tests pin down what may and may not
// happen. Profile "p1": owner "owner1" (alone), kind self.

const fs = require("fs");

const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require("@firebase/rules-unit-testing");

const {
  doc,
  getDoc,
  getDocs,
  setDoc,
  updateDoc,
  deleteDoc,
  collection,
  query,
  where,
  writeBatch,
  serverTimestamp,
  arrayUnion,
  Timestamp,
} = require("firebase/firestore");

let env;

const DAY = 24 * 60 * 60 * 1000;
const ahead = (ms) => Timestamp.fromDate(new Date(Date.now() + ms));
const ago = (ms) => Timestamp.fromDate(new Date(Date.now() - ms));

const CODE = "ABCDEFGHJKMN"; // 12 characters from the allowed alphabet
const CODE2 = "PQRSTUVWXYZ2";

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: "medapp-staging",
    firestore: {
      host: "127.0.0.1",
      port: 8080,
      rules: fs.readFileSync("firestore.rules", "utf8"),
    },
  });
});

afterAll(async () => {
  if (env) await env.cleanup();
});

const invite = (over = {}) => ({
  profileId: "p1",
  inviterUid: "owner1",
  inviterName: "Owner",
  profileName: "Amina",
  role: "viewer",
  editMedications: false,
  logDoses: false,
  health: false,
  status: "pending",
  acceptedBy: null,
  createdAt: ago(1000),
  expiresAt: ahead(7 * DAY),
  ...over,
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, "profiles", "p1"), {
      ownerUid: "owner1",
      kind: "self",
      name: "Amina",
      timezone: "Asia/Karachi",
      roles: { owner1: "owner" },
      memberUids: ["owner1"],
      healthUids: ["owner1"],
      permissions: {},
    });
    await setDoc(doc(db, "profiles", "p2"), {
      ownerUid: "other",
      kind: "self",
      name: "Other",
      timezone: "Asia/Karachi",
      roles: { other: "owner" },
      memberUids: ["other"],
      healthUids: ["other"],
      permissions: {},
    });
    await setDoc(doc(db, "invites", CODE), invite());
  });
});

const dbOf = (uid) => env.authenticatedContext(uid).firestore();

/** The three writes of accepting an invite, as the app does them. */
function acceptBatch(db, uid, opts = {}) {
  const {
    code = CODE,
    role = "viewer",
    perms = { editMedications: false, logDoses: false },
    health = false,
    skipInvite = false,
    skipClaim = false,
    skipProfile = false,
    extraMember = null,
    claimCode = code,
  } = opts;
  const batch = writeBatch(db);
  if (!skipInvite) {
    batch.update(doc(db, "invites", code), {
      status: "accepted",
      acceptedBy: uid,
      acceptedAt: serverTimestamp(),
    });
  }
  if (!skipClaim) {
    batch.set(doc(db, "profiles", "p1", "inviteClaims", uid), {
      code: claimCode,
      createdAt: serverTimestamp(),
    });
  }
  if (!skipProfile) {
    const members = extraMember ? [uid, extraMember] : [uid];
    const data = {
      memberUids: arrayUnion(...members),
      [`roles.${uid}`]: role,
      [`permissions.${uid}`]: perms,
      updatedAt: serverTimestamp(),
    };
    if (health) data.healthUids = arrayUnion(uid);
    batch.update(doc(db, "profiles", "p1"), data);
  }
  return batch.commit();
}

describe("Creating an invite", () => {
  const ref = (db, code = CODE2) => doc(db, "invites", code);
  const fresh = (over = {}) => ({
    ...invite(over),
    createdAt: serverTimestamp(),
  });

  test("the owner can create a viewer invite", async () => {
    await assertSucceeds(
      setDoc(ref(dbOf("owner1")), { ...fresh(), expiresAt: ahead(7 * DAY) })
    );
  });

  test("the owner can offer a caregiver permissions and health access", async () => {
    await assertSucceeds(
      setDoc(
        ref(dbOf("owner1")),
        fresh({
          role: "caregiver",
          editMedications: true,
          logDoses: true,
          health: true,
        })
      )
    );
  });

  test("someone who is not the owner cannot invite to the profile", async () => {
    await assertFails(setDoc(ref(dbOf("stranger")), fresh({ inviterUid: "stranger" })));
  });

  test("the inviter must be the signed-in user", async () => {
    await assertFails(setDoc(ref(dbOf("owner1")), fresh({ inviterUid: "someone" })));
  });

  test("a viewer cannot be offered write permissions", async () => {
    await assertFails(
      setDoc(ref(dbOf("owner1")), fresh({ role: "viewer", logDoses: true }))
    );
  });

  test("the owner role cannot be offered", async () => {
    await assertFails(setDoc(ref(dbOf("owner1")), fresh({ role: "owner" })));
  });

  test("it cannot be born accepted", async () => {
    await assertFails(
      setDoc(ref(dbOf("owner1")), fresh({ status: "accepted", acceptedBy: "x" }))
    );
  });

  test("it cannot last longer than 30 days or be already expired", async () => {
    await assertFails(
      setDoc(ref(dbOf("owner1")), fresh({ expiresAt: ahead(31 * DAY) }))
    );
    await assertFails(
      setDoc(ref(dbOf("owner1")), fresh({ expiresAt: ago(1000) }))
    );
  });

  test("the code must have the right shape", async () => {
    await assertFails(setDoc(doc(dbOf("owner1"), "invites", "short"), fresh()));
    await assertFails(
      setDoc(doc(dbOf("owner1"), "invites", "ABCDEFGHJKMO"), fresh()) // has O
    );
  });

  test("extra fields are refused", async () => {
    await assertFails(setDoc(ref(dbOf("owner1")), { ...fresh(), admin: true }));
  });

  test("a signed-out user cannot create one", async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(setDoc(ref(db), fresh()));
  });
});

describe("Reading invites", () => {
  test("any signed-in user who knows the code can read that invite", async () => {
    await assertSucceeds(getDoc(doc(dbOf("stranger"), "invites", CODE)));
  });

  test("a signed-out user cannot", async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, "invites", CODE)));
  });

  test("nobody can list all invites", async () => {
    await assertFails(getDocs(collection(dbOf("stranger"), "invites")));
  });

  test("the owner can list their own invites", async () => {
    await assertSucceeds(
      getDocs(
        query(collection(dbOf("owner1"), "invites"), where("inviterUid", "==", "owner1"))
      )
    );
  });

  test("someone else cannot list another person's invites", async () => {
    await assertFails(
      getDocs(
        query(collection(dbOf("stranger"), "invites"), where("inviterUid", "==", "owner1"))
      )
    );
  });
});

describe("Revoking and deleting", () => {
  test("the owner can revoke a pending invite", async () => {
    await assertSucceeds(
      updateDoc(doc(dbOf("owner1"), "invites", CODE), { status: "revoked" })
    );
  });

  test("a stranger cannot revoke", async () => {
    await assertFails(
      updateDoc(doc(dbOf("stranger"), "invites", CODE), { status: "revoked" })
    );
  });

  test("an accepted invite cannot be revoked", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await updateDoc(doc(ctx.firestore(), "invites", CODE), {
        status: "accepted",
        acceptedBy: "u2",
      });
    });
    await assertFails(
      updateDoc(doc(dbOf("owner1"), "invites", CODE), { status: "revoked" })
    );
  });

  test("the owner cannot change anything else on an invite", async () => {
    await assertFails(
      updateDoc(doc(dbOf("owner1"), "invites", CODE), {
        status: "revoked",
        role: "caregiver",
      })
    );
  });

  test("the owner can delete their invite; a stranger cannot", async () => {
    await assertFails(deleteDoc(doc(dbOf("stranger"), "invites", CODE)));
    await assertSucceeds(deleteDoc(doc(dbOf("owner1"), "invites", CODE)));
  });
});

describe("Accepting an invite", () => {
  test("a viewer joins with exactly what was offered", async () => {
    const db = dbOf("u2");
    await assertSucceeds(acceptBatch(db, "u2"));
    const snap = await assertSucceeds(getDoc(doc(db, "profiles", "p1")));
    expect(snap.data().memberUids).toEqual(["owner1", "u2"]);
    expect(snap.data().roles.u2).toBe("viewer");
    expect(snap.data().healthUids).toEqual(["owner1"]);
  });

  test("a caregiver joins with the offered permissions and health access", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(
        doc(ctx.firestore(), "invites", CODE),
        invite({
          role: "caregiver",
          editMedications: true,
          logDoses: false,
          health: true,
        })
      );
    });
    const db = dbOf("u2");
    await assertSucceeds(
      acceptBatch(db, "u2", {
        role: "caregiver",
        perms: { editMedications: true, logDoses: false },
        health: true,
      })
    );
    const snap = await getDoc(doc(db, "profiles", "p1"));
    expect(snap.data().healthUids).toEqual(["owner1", "u2"]);
  });

  test("after joining, the person can read the profile; before, not", async () => {
    await assertFails(getDoc(doc(dbOf("u2"), "profiles", "p1")));
    await acceptBatch(dbOf("u2"), "u2");
    await assertSucceeds(getDoc(doc(dbOf("u2"), "profiles", "p1")));
  });

  test("the profile cannot be joined without accepting the invite", async () => {
    await assertFails(acceptBatch(dbOf("u2"), "u2", { skipInvite: true }));
  });

  test("the invite cannot be accepted without joining the profile", async () => {
    await assertFails(acceptBatch(dbOf("u2"), "u2", { skipProfile: true }));
  });

  test("joining without the claim is refused", async () => {
    await assertFails(acceptBatch(dbOf("u2"), "u2", { skipClaim: true }));
  });

  test("a bigger role than offered is refused", async () => {
    await assertFails(
      acceptBatch(dbOf("u2"), "u2", {
        role: "caregiver",
        perms: { editMedications: false, logDoses: false },
      })
    );
  });

  test("more permissions than offered are refused", async () => {
    await assertFails(
      acceptBatch(dbOf("u2"), "u2", {
        perms: { editMedications: true, logDoses: false },
      })
    );
  });

  test("health access that was not offered is refused", async () => {
    await assertFails(acceptBatch(dbOf("u2"), "u2", { health: true }));
  });

  test("adding a second person in the same write is refused", async () => {
    await assertFails(acceptBatch(dbOf("u2"), "u2", { extraMember: "buddy" }));
  });

  test("an expired invite cannot be accepted", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(
        doc(ctx.firestore(), "invites", CODE),
        invite({ expiresAt: ago(1000) })
      );
    });
    await assertFails(acceptBatch(dbOf("u2"), "u2"));
  });

  test("a revoked invite cannot be accepted", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await updateDoc(doc(ctx.firestore(), "invites", CODE), { status: "revoked" });
    });
    await assertFails(acceptBatch(dbOf("u2"), "u2"));
  });

  test("an invite works once: a second person cannot reuse it", async () => {
    await assertSucceeds(acceptBatch(dbOf("u2"), "u2"));
    await assertFails(acceptBatch(dbOf("u3"), "u3"));
  });

  test("the person cannot accept as somebody else", async () => {
    const db = dbOf("u2");
    const batch = writeBatch(db);
    batch.update(doc(db, "invites", CODE), {
      status: "accepted",
      acceptedBy: "u3",
      acceptedAt: serverTimestamp(),
    });
    batch.set(doc(db, "profiles", "p1", "inviteClaims", "u2"), {
      code: CODE,
      createdAt: serverTimestamp(),
    });
    batch.update(doc(db, "profiles", "p1"), {
      memberUids: arrayUnion("u2"),
      "roles.u2": "viewer",
      "permissions.u2": { editMedications: false, logDoses: false },
      updatedAt: serverTimestamp(),
    });
    await assertFails(batch.commit());
  });

  test("a claim for somebody else's uid is refused", async () => {
    await assertFails(
      setDoc(doc(dbOf("u2"), "profiles", "p1", "inviteClaims", "u3"), {
        code: CODE,
        createdAt: serverTimestamp(),
      })
    );
  });

  test("an invite for another profile cannot be used to join this one", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(
        doc(ctx.firestore(), "invites", CODE2),
        invite({ profileId: "p2", inviterUid: "other" })
      );
    });
    // The claim names the p2 invite, but the profile being joined is p1.
    await assertFails(acceptBatch(dbOf("u2"), "u2", { code: CODE2 }));
  });

  test("an invite from someone who no longer owns the profile is refused", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(
        doc(ctx.firestore(), "invites", CODE),
        invite({ inviterUid: "former-owner" })
      );
    });
    await assertFails(acceptBatch(dbOf("u2"), "u2"));
  });

  test("the inviter cannot accept their own invite", async () => {
    await assertFails(acceptBatch(dbOf("owner1"), "owner1"));
  });

  test("a person already on the profile cannot join again", async () => {
    await assertSucceeds(acceptBatch(dbOf("u2"), "u2"));
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), "invites", CODE2), invite());
    });
    await assertFails(acceptBatch(dbOf("u2"), "u2", { code: CODE2 }));
  });

  test("a full profile (20 people) cannot take another", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      const uids = Array.from({ length: 20 }, (_, i) => `m${i}`);
      uids[0] = "owner1";
      const roles = {};
      for (const u of uids) roles[u] = u === "owner1" ? "owner" : "viewer";
      await updateDoc(doc(ctx.firestore(), "profiles", "p1"), {
        memberUids: uids,
        roles,
      });
    });
    await assertFails(acceptBatch(dbOf("u2"), "u2"));
  });

  test("the joined person cannot later change their own role", async () => {
    const db = dbOf("u2");
    await acceptBatch(db, "u2");
    await assertFails(
      updateDoc(doc(db, "profiles", "p1"), {
        "roles.u2": "caregiver",
        updatedAt: serverTimestamp(),
      })
    );
  });
});

describe("Creating a dependent profile (as the app does)", () => {
  const payload = (uid, over = {}) => ({
    ownerUid: uid,
    kind: "dependent",
    name: "Sara",
    timezone: "Asia/Karachi",
    roles: { [uid]: "owner" },
    memberUids: [uid],
    healthUids: [uid],
    permissions: {},
    dob: null,
    relationship: "Daughter",
    color: "#4F46E5",
    missedAfterMin: 30,
    conditions: [],
    archivedAt: null,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...over,
  });

  test("a signed-in user can create a dependent they own", async () => {
    await assertSucceeds(
      setDoc(doc(dbOf("u2"), "profiles", "dep1"), payload("u2"))
    );
  });

  test("without a relationship (null) it also works", async () => {
    await assertSucceeds(
      setDoc(
        doc(dbOf("u2"), "profiles", "dep2"),
        payload("u2", { relationship: null })
      )
    );
  });

  test("a profile cannot be created with somebody else as owner", async () => {
    await assertFails(
      setDoc(doc(dbOf("u2"), "profiles", "dep3"), payload("owner1"))
    );
  });

  test("the owner of a dependent can invite to it", async () => {
    await setDoc(doc(dbOf("u2"), "profiles", "dep1"), payload("u2"));
    await assertSucceeds(
      setDoc(doc(dbOf("u2"), "invites", CODE2), {
        ...invite({ profileId: "dep1", inviterUid: "u2" }),
        createdAt: serverTimestamp(),
      })
    );
  });
});

describe("The owner manages members", () => {
  // p1 with the owner and two people who joined: cg (caregiver, health) and vw.
  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await updateDoc(doc(ctx.firestore(), "profiles", "p1"), {
        memberUids: ["owner1", "cg", "vw"],
        healthUids: ["owner1", "cg"],
        roles: { owner1: "owner", cg: "caregiver", vw: "viewer" },
        permissions: {
          cg: { editMedications: true, logDoses: true },
          vw: { editMedications: false, logDoses: false },
        },
      });
    });
  });

  const p1 = (db) => doc(db, "profiles", "p1");
  const { arrayRemove, deleteField } = require("firebase/firestore");

  test("the owner can change a member's role and permissions", async () => {
    await assertSucceeds(
      updateDoc(p1(dbOf("owner1")), {
        "roles.vw": "caregiver",
        "permissions.vw": { editMedications: false, logDoses: true },
        updatedAt: serverTimestamp(),
      })
    );
  });

  test("the owner can give and take back health access", async () => {
    await assertSucceeds(
      updateDoc(p1(dbOf("owner1")), {
        healthUids: arrayUnion("vw"),
        updatedAt: serverTimestamp(),
      })
    );
    await assertSucceeds(
      updateDoc(p1(dbOf("owner1")), {
        healthUids: arrayRemove("cg"),
        updatedAt: serverTimestamp(),
      })
    );
  });

  test("the owner can remove a member completely", async () => {
    await assertSucceeds(
      updateDoc(p1(dbOf("owner1")), {
        memberUids: arrayRemove("cg"),
        healthUids: arrayRemove("cg"),
        "roles.cg": deleteField(),
        "permissions.cg": deleteField(),
        updatedAt: serverTimestamp(),
      })
    );
    await assertFails(getDoc(p1(dbOf("cg"))));
  });

  test("removing but leaving the role entry is refused", async () => {
    await assertFails(
      updateDoc(p1(dbOf("owner1")), {
        memberUids: arrayRemove("cg"),
        healthUids: arrayRemove("cg"),
        "permissions.cg": deleteField(),
      })
    );
  });

  test("health access for someone who is not a member is refused", async () => {
    await assertFails(
      updateDoc(p1(dbOf("owner1")), { healthUids: arrayUnion("stranger") })
    );
  });

  test("the owner cannot add a member directly (only invites add people)", async () => {
    await assertFails(
      updateDoc(p1(dbOf("owner1")), {
        memberUids: arrayUnion("friend"),
        "roles.friend": "caregiver",
      })
    );
  });

  test("the owner cannot remove or demote themself", async () => {
    await assertFails(
      updateDoc(p1(dbOf("owner1")), {
        memberUids: arrayRemove("owner1"),
        "roles.owner1": deleteField(),
      })
    );
    await assertFails(updateDoc(p1(dbOf("owner1")), { "roles.owner1": "viewer" }));
    await assertFails(
      updateDoc(p1(dbOf("owner1")), { healthUids: arrayRemove("owner1") })
    );
  });

  test("the owner cannot hand the profile to somebody else this way", async () => {
    await assertFails(updateDoc(p1(dbOf("owner1")), { ownerUid: "cg" }));
  });

  test("an unknown role is refused", async () => {
    await assertFails(updateDoc(p1(dbOf("owner1")), { "roles.vw": "admin" }));
  });

  test("a member cannot change roles, permissions or other members", async () => {
    await assertFails(
      updateDoc(p1(dbOf("cg")), {
        "permissions.cg": { editMedications: true, logDoses: true, admin: true },
        "roles.cg": "owner",
      })
    );
    await assertFails(updateDoc(p1(dbOf("vw")), { "roles.vw": "caregiver" }));
    await assertFails(
      updateDoc(p1(dbOf("cg")), {
        memberUids: arrayRemove("vw"),
        "roles.vw": deleteField(),
        "permissions.vw": deleteField(),
      })
    );
  });

  test("a stranger cannot change anything", async () => {
    await assertFails(updateDoc(p1(dbOf("stranger")), { "roles.vw": "caregiver" }));
  });
});

describe("Who joined (the claim keeps the name)", () => {
  test("the claim may carry the person's name, 100 characters at most", async () => {
    const db = dbOf("u2");
    await assertSucceeds(
      setDoc(doc(db, "profiles", "p1", "inviteClaims", "u2"), {
        code: CODE,
        createdAt: serverTimestamp(),
        displayName: "Bilal",
      })
    );
    await assertFails(
      setDoc(doc(db, "profiles", "p1", "inviteClaims", "u2"), {
        code: CODE,
        createdAt: serverTimestamp(),
        displayName: "x".repeat(101),
      })
    );
  });

  test("the owner can read the claim (to show who joined); a stranger cannot", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), "profiles", "p1", "inviteClaims", "u2"), {
        code: CODE,
        createdAt: new Date(),
        displayName: "Bilal",
      });
    });
    await assertSucceeds(getDoc(doc(dbOf("owner1"), "profiles", "p1", "inviteClaims", "u2")));
    await assertFails(getDoc(doc(dbOf("stranger"), "profiles", "p1", "inviteClaims", "u2")));
  });
});
