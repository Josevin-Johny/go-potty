import {Auth} from "firebase-admin/auth";
import {afterEach, beforeEach, describe, expect, jest, test} from "@jest/globals";
import {UserService} from "../src/user_service";

describe("UserService", () => {
  let mockAuth: jest.Mocked<Pick<Auth, "createUser" | "setCustomUserClaims">>;
  let userService: UserService;

  const defaultParams = {
    email: "test@example.com",
    password: "password123",
    orgId: "org1",
    role: "viewer",
  };

  beforeEach(() => {
    mockAuth = {
      createUser: jest.fn(),
      setCustomUserClaims: jest.fn(),
    };
    userService = new UserService(mockAuth as unknown as Auth);
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  test("creates an auth user with the given email and password", async () => {
    (mockAuth.createUser as jest.Mock).mockResolvedValue({uid: "uid-1"});
    (mockAuth.setCustomUserClaims as jest.Mock).mockResolvedValue(undefined);

    await userService.createUser(defaultParams);

    expect(mockAuth.createUser).toHaveBeenCalledWith({
      email: "test@example.com",
      password: "password123",
    });
  });

  test("sets custom claims with orgId and role on the created user", async () => {
    (mockAuth.createUser as jest.Mock).mockResolvedValue({uid: "uid-1"});
    (mockAuth.setCustomUserClaims as jest.Mock).mockResolvedValue(undefined);

    await userService.createUser({...defaultParams, orgId: "org-abc", role: "editor"});

    expect(mockAuth.setCustomUserClaims).toHaveBeenCalledWith("uid-1", {
      orgId: "org-abc",
      role: "editor",
    });
  });

  test("returns the uid of the created user", async () => {
    (mockAuth.createUser as jest.Mock).mockResolvedValue({uid: "expected-uid"});
    (mockAuth.setCustomUserClaims as jest.Mock).mockResolvedValue(undefined);

    const uid = await userService.createUser(defaultParams);

    expect(uid).toBe("expected-uid");
  });

  test("throws when user creation fails and does not set claims", async () => {
    (mockAuth.createUser as jest.Mock).mockRejectedValue(
      new Error("EMAIL_ALREADY_EXISTS")
    );

    await expect(userService.createUser(defaultParams)).rejects.toThrow(
      "EMAIL_ALREADY_EXISTS"
    );
    expect(mockAuth.setCustomUserClaims).not.toHaveBeenCalled();
  });

  test("throws when setting custom claims fails", async () => {
    (mockAuth.createUser as jest.Mock).mockResolvedValue({uid: "uid-1"});
    (mockAuth.setCustomUserClaims as jest.Mock).mockRejectedValue(
      new Error("CLAIMS_ERROR")
    );

    await expect(userService.createUser(defaultParams)).rejects.toThrow(
      "CLAIMS_ERROR"
    );
  });
});
