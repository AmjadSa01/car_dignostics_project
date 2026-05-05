<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ObdDevice extends Model
{
    protected $fillable = [
        'owner_user_id',
        'vehicle_id',
        'device_uid',
        'display_name',
        'connection_type',
        'mac_address',
        'ip_address',
        'firmware_version',
        'is_active',
        'last_connected_at',
    ];

    protected function casts(): array
    {
        return [
            'is_active'         => 'boolean',
            'last_connected_at' => 'datetime',
        ];
    }

    public function owner()
    {
        return $this->belongsTo(User::class, 'owner_user_id');
    }

    public function vehicle()
    {
        return $this->belongsTo(Vehicle::class);
    }

    public function sessions()
    {
        return $this->hasMany(ObdSession::class, 'obd_device_id');
    }
}
