<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DtcCodeTranslation extends Model
{
    protected $fillable = [
        'dtc_code_id',
        'language_code',
        'title',
        'description',
        'recommended_action',
    ];

    public function dtcCode()
    {
        return $this->belongsTo(DtcCode::class, 'dtc_code_id');
    }
}
