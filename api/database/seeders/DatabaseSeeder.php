<?php

namespace Database\Seeders;

use App\Models\Role;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Roles
        $admin = Role::firstOrCreate(['code' => 'admin'], ['name' => 'Administrator']);
        Role::firstOrCreate(['code' => 'owner'], ['name' => 'Car Owner']);

        // Default admin account — change password after first login
        User::firstOrCreate(
            ['email' => 'admin@example.com'],
            [
                'role_id'       => $admin->id,
                'full_name'     => 'System Admin',
                'phone'         => '+10000000000',
                'password_hash' => Hash::make('Admin@1234'),
            ]
        );
    }
}
