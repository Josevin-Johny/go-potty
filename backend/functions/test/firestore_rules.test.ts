import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import {afterAll, beforeAll, beforeEach, describe, test} from "@jest/globals";
import {doc, getDoc, setDoc} from "firebase/firestore";
import * as fs from "fs";
import {setLogLevel} from "firebase/firestore";

let testEnv: RulesTestEnvironment;

const childData = {
  name: "Alice",
  dateOfBirth: new Date("2020-01-01"),
  dateJoined: new Date("2023-09-01"),
  createdAt: new Date(),
  createdBy: "user-1",
};

const childPath = "organisations/org-1/children/child-1";

beforeAll(async () => {
  setLogLevel("error");
  testEnv = await initializeTestEnvironment({
    projectId: "example",
    firestore: {
      host: "localhost",
      port: 8080,
      rules: fs.readFileSync("../firestore.rules", "utf8"),
    },
  });
});

beforeEach(async () => {
  await testEnv.clearFirestore();
});

afterAll(async () => {
  await testEnv.cleanup();
});

describe("Firestore security rules", () => {
  test("unauthenticated user cannot read children", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), childPath), childData);
    });

    const ctx = testEnv.unauthenticatedContext();
    await assertFails(getDoc(doc(ctx.firestore(), childPath)));
  });

  test("viewer can read children in their own organisation", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), childPath), childData);
    });

    const ctx = testEnv.authenticatedContext("user-1", {orgId: "org-1", role: "viewer"});
    await assertSucceeds(getDoc(doc(ctx.firestore(), childPath)));
  });

  test("viewer cannot create children", async () => {
    const ctx = testEnv.authenticatedContext("user-1", {orgId: "org-1", role: "viewer"});
    await assertFails(setDoc(doc(ctx.firestore(), childPath), childData));
  });

  test("editor can create children", async () => {
    const ctx = testEnv.authenticatedContext("user-1", {orgId: "org-1", role: "editor"});
    await assertSucceeds(setDoc(doc(ctx.firestore(), childPath), childData));
  });

  test("user cannot read children from another organisation", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), "organisations/org-2/children/child-1"), childData);
    });

    const ctx = testEnv.authenticatedContext("user-1", {orgId: "org-1", role: "viewer"});
    await assertFails(
      getDoc(doc(ctx.firestore(), "organisations/org-2/children/child-1"))
    );
  });
});
