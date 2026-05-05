<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ObdReading extends Model
{
    public $timestamps = false;

    protected $fillable = [
        'session_id',
        'captured_at',
        'rpm',
        'engine_temperature_c',
        'oil_pressure_psi',
        'speed_kph',
        'battery_voltage_v',
        'fuel_consumption_l_per_100km',
        'raw_payload',
    ];

    protected function casts(): array
    {
        return [
            'captured_at' => 'datetime',
            'raw_payload' => 'array',
        ];
    }

    public function session()
    {
        return $this->belongsTo(ObdSession::class);
    }
}
