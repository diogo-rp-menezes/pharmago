import { Injectable } from '@nestjs/common';
import { CreateUserDto } from './dto/create-user.dto';
import { User } from './entities/user.entity';

@Injectable()
export class UsersService {
  // Placeholder for database interaction
  private readonly users: User[] = [];

  async create(createUserDto: CreateUserDto): Promise<User> {
    console.log('--- DTO ---');
    console.log(createUserDto);

    // TODO: Hash password before saving
    const newUser = new User();
    newUser.id = String(this.users.length + 1);
    newUser.name = createUserDto.name;
    newUser.email = createUserDto.email;
    newUser.password = `hashed_${createUserDto.password}`; // Placeholder for hashed password
    
    console.log('--- New User ---');
    console.log(newUser);

    this.users.push(newUser);

    // Return a user object without the password
    const { password, ...result } = newUser;
    return result as User;
  }
}
