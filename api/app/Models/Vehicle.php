<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Vehicle extends Model
{
    protected $fillable = [
        'owner_user_id',
        'vin',
        'nickname',
        'make',
        'model',
        'model_year',
        'fuel_type',
    ];

    public function owner()
    {
        return $this->belongsTo(User::class, 'owner_user_id');
    }

    public function obdDevices()
    {
        return $this->hasMany(ObdDevice::class);
    }

    public function obdSessions()
    {
        return $this->hasMany(ObdSession::class);
    }

    public function malfunctions()
    {
        return $this->hasMany(Malfunction::class);
    }

    public function alerts()
    {
        return $this->hasMany(Alert::class);
    }

    public function diagnoses()
    {
        return $this->hasMany(AiDiagnosis::class);
    }
}
