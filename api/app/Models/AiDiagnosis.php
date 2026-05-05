<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AiDiagnosis extends Model
{
    protected $table = 'ai_diagnoses';

    // ai_diagnoses table has created_at but no updated_at
    const UPDATED_AT = null;

    protected $fillable = [
        'vehicle_id',
        'session_id',
        'model_name',
        'model_version',
        'diagnosis_summary',
        'diagnosis_details',
        'severity',
        'confidence_score',
        'diagnosed_at',
    ];

    protected function casts(): array
    {
        return [
            'diagnosed_at'    => 'datetime',
            'confidence_score'=> 'float',
        ];
    }

    public function vehicle()
    {
        return $this->belongsTo(Vehicle::class);
    }

    public function session()
    {
        return $this->belongsTo(ObdSession::class);
    }

    public function dtcCodes()
    {
        return $this->belongsToMany(
            DtcCode::class,
            'diagnosis_dtc_map',
            'diagnosis_id',
            'dtc_code_id'
        )->withPivot('is_primary_cause', 'note');
    }

    public function malfunctions()
    {
        return $this->hasMany(Malfunction::class, 'diagnosis_id');
    }
}
