<?php

declare(strict_types=1);

namespace App\Greeting\SayHello;

use App\Greeting\Greeting;
use App\Greeting\GreetingError;
use Ocean\Http\Response;
use Ocean\Result;

/** The HTTP answer for the greeting, and for every GreetingError case. */
final readonly class SayHelloResponder
{
    /**
     * @param Result<Greeting, GreetingError> $result
     */
    public function respond(Result $result): Response
    {
        return $result->match(
            ok: static fn (Greeting $greeting): Response => Response::text($greeting->text()),
            err: static fn (GreetingError $error): Response => match ($error) {
                GreetingError::BlankName => Response::text('a name cannot be blank', 422),
                GreetingError::NameTooLong => Response::text(
                    'a name has at most ' . SayHelloHandler::MAX_LENGTH . ' characters',
                    422,
                ),
            },
        );
    }
}
