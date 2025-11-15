export class User {
  id: string;
  name: string;
  email: string;
  password?: string; // Password should be optional on return
  createdAt: Date;
  updatedAt: Date;
}
