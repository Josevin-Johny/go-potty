import {initializeApp} from "firebase-admin/app";
import {UserService} from "../user_service";

// Run this script with 'npm run script:create_user <email> <password> <orgId> <role>'.

initializeApp({projectId: "example"});

const [emailArg, passwordArg, orgIdArg, roleArg] = process.argv.slice(2);

if (!emailArg || !passwordArg || !orgIdArg || !roleArg) {
  console.log("Usage: npm run script:create_user <email> <password> <orgId> <role>");
  process.exit(-1);
}

async function main() {
  const service = new UserService();
  const uid = await service.createUser({
    email: emailArg,
    password: passwordArg,
    orgId: orgIdArg,
    role: roleArg,
  });
  console.log(`User created successfully. uid: ${uid}`);
}

main().catch((err) => {
  console.error("Failed to create user:", err.message);
  process.exit(-1);
});
