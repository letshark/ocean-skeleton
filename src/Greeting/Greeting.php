<?php

declare(strict_types=1);

namespace App\Greeting;

/**
 * A greeting for someone, the domain's answer. Domain code knows nothing
 * of HTTP: the Responder decides what a Greeting looks like on the wire.
 */
final readonly class Greeting
{
    public function __construct(
        public string $name,
    ) {}

    public function text(): string
    {
        return "Hello, {$this->name}!";
    }
}
