<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ObdSession extends Model
{
    protected $fillable = [
        'vehicle_id',
        'obd_device_id',
        'started_at',
        'ended_at',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'started_at' => 'datetime',
            'ended_at'   => 'datetime',
        ];
    }

    public function vehicle()
    {
        return $this->belongsTo(Vehicle::class);
    }

    public function device()
    {
        return $this->belongsTo(ObdDevice::class, 'obd_device_id');
    }

    public function readings()
    {
        return $this->hasMany(ObdReading::class, 'session_id');
    }

    public function diagnosis()
    {
        return $this->hasOne(AiDiagnosis::class, 'session_id');
    }
}
