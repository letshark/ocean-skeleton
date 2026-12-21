<?php

declare(strict_types=1);

namespace App\Greeting\SayHello;

use App\Greeting\Greeting;
use App\Greeting\GreetingError;
use Ocean\Result;

/**
 * The domain rule: a name is not blank and has at most MAX_LENGTH
 * characters. It returns a Result instead of throwing, so the caller
 * cannot forget the error.
 */
final readonly class SayHelloHandler
{
    public const int MAX_LENGTH = 50;

    /**
     * @return Result<Greeting, GreetingError>
     */
    public function handle(string $name): Result
    {
        $name = trim($name);
        if ($name === '') {
            return Result::err(GreetingError::BlankName);
        }
        if (mb_strlen($name) > self::MAX_LENGTH) {
            return Result::err(GreetingError::NameTooLong);
        }

        return Result::ok(new Greeting($name));
    }
}
