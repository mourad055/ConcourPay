<?php

namespace App\Enums;

enum StatutInscription: string
{
    case EN_ATTENTE = 'EN_ATTENTE';
    case PAYEE = 'PAYEE';
    case CONFIRMEE = 'CONFIRMEE';
    case REJETEE = 'REJETEE';
}
