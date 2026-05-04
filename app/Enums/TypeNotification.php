<?php

namespace App\Enums;

enum TypeNotification: string
{
    case INSCRIPTION = 'INSCRIPTION';
    case PAIEMENT = 'PAIEMENT';
    case RECU = 'RECU';
}
