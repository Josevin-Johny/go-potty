import {Auth, getAuth} from "firebase-admin/auth";

export interface CreateUserParams {
  email: string;
  password: string;
  orgId: string;
  role: string;
}

export class UserService {
  private readonly auth: Auth;

  constructor(auth: Auth = getAuth()) {
    this.auth = auth;
  }

  async createUser(params: CreateUserParams): Promise<string> {
    const {email, password, orgId, role} = params;

    const userRecord = await this.auth.createUser({email, password});
    await this.auth.setCustomUserClaims(userRecord.uid, {orgId, role});

    return userRecord.uid;
  }
}
