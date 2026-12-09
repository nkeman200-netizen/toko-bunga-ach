<?php

namespace Tests\Support;

use CodeIgniter\Email\Email;

/**
 * Stub Email ringan untuk pengujian PHPUnit tanpa mengirim email SMTP nyata.
 */
class MockEmail extends Email
{
    /** @var list<array{to: string, subject: string, body: string}> */
    public array $sentMessages = [];

    private string $lastTo      = '';
    private string $lastSubject = '';
    private string $lastBody    = '';
    public bool $shouldSucceed  = true;

    public function __construct()
    {
        parent::__construct(config('Email'));
    }

    public function setFrom($from, $name = '', $returnPath = null)
    {
        return $this;
    }

    public function setTo($to)
    {
        $this->lastTo = is_array($to) ? implode(',', $to) : (string) $to;

        return $this;
    }

    public function setSubject($subject)
    {
        $this->lastSubject = (string) $subject;

        return $this;
    }

    public function setMessage($body)
    {
        $this->lastBody = (string) $body;

        return $this;
    }

    public function send($autoClear = true)
    {
        if (! $this->shouldSucceed) {
            return false;
        }

        $this->sentMessages[] = [
            'to'      => $this->lastTo,
            'subject' => $this->lastSubject,
            'body'    => $this->lastBody,
        ];

        return true;
    }

    public function printDebugger($include = ['headers', 'subject', 'body'])
    {
        return 'MockEmail debugger output';
    }
}
