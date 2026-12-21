<?php

declare(strict_types=1);

namespace App\Greeting;

/**
 * Why there is no greeting. A Responder must answer every case: a case
 * added here and not handled there fails `sea build`.
 */
enum GreetingError
{
    case BlankName;
    case NameTooLong;
}
