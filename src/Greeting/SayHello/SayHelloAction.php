<?php

declare(strict_types=1);

namespace App\Greeting\SayHello;

use Ocean\Http\Response;
use Ocean\Routing\Route;

/**
 * One endpoint, one Action (ADR: Action-Domain-Responder). The Action only
 * connects: the route's parameter goes to the domain Handler, and the
 * Handler's Result to the Responder. The container `sea build` compiles
 * passes both in.
 */
#[Route('GET', '/hello/{name}')]
final readonly class SayHelloAction
{
    public function __construct(
        private SayHelloHandler $handler,
        private SayHelloResponder $responder,
    ) {}

    public function __invoke(string $name): Response
    {
        return $this->responder->respond($this->handler->handle($name));
    }
}
