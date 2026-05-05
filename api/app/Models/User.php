<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'role_id',
        'full_name',
        'phone',
        'email',
        'password_hash',
        'preferred_language',
        'theme_preference',
        'account_status',
        'last_login_at',
        'deleted_at',
    ];

    protected $hidden = ['password_hash', 'remember_token'];

    // Laravel uses getAuthPassword() to check credentials
    public function getAuthPassword(): string
    {
        return $this->password_hash;
    }

    protected function casts(): array
    {
        return [
            'last_login_at' => 'datetime',
            'deleted_at'    => 'datetime',
        ];
    }

    public function role()
    {
        return $this->belongsTo(Role::class);
    }

    public function vehicles()
    {
        return $this->hasMany(Vehicle::class, 'owner_user_id');
    }

    public function obdDevices()
    {
        return $this->hasMany(ObdDevice::class, 'owner_user_id');
    }

    public function alerts()
    {
        return $this->hasMany(Alert::class);
    }

    public function isAdmin(): bool
    {
        return optional($this->role)->code === 'admin';
    }

    public function isOwner(): bool
    {
        return optional($this->role)->code === 'owner';
    }
}
