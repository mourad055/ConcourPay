<?php

namespace App\Enums;

enum CanalNotification: string
{
    case SMS = 'SMS';
    case EMAIL = 'EMAIL';
    case PDF = 'PDF';
}
