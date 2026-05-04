<?php

namespace App\Models;

use App\Enums\CanalNotification;
use App\Enums\TypeNotification;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Notification extends Model
{
    use HasFactory;

    protected $table = 'notifications';

    protected $guarded = [];

    protected $casts = [
        'type' => TypeNotification::class,
        'canal' => CanalNotification::class,
        'tentatives' => 'integer',
        'date_envoi' => 'datetime',
    ];

    public function paiement(): BelongsTo
    {
        return $this->belongsTo(Paiement::class);
    }
}
