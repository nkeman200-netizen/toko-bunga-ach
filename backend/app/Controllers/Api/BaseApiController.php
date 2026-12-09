<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use CodeIgniter\HTTP\ResponseInterface;
use Config\Services;

/**
 * Induk datar seluruh Controller REST API agar amplop JSON & validasi seragam.
 */
abstract class BaseApiController extends BaseController
{
    /**
     * Mengembalikan respons JSON sukses dengan amplop standar.
     */
    protected function successResponse(mixed $data = null, string $message = 'Berhasil.', int $statusCode = 200): ResponseInterface
    {
        return $this->response
            ->setStatusCode($statusCode)
            ->setJSON([
                'success' => true,
                'message' => $message,
                'data'    => $data,
            ]);
    }

    /**
     * Mengembalikan respons JSON gagal dengan amplop standar.
     *
     * @param array<string, string>|null $errors
     */
    protected function errorResponse(string $message, int $statusCode = 400, ?array $errors = null): ResponseInterface
    {
        return $this->response
            ->setStatusCode($statusCode)
            ->setJSON([
                'success' => false,
                'message' => $message,
                'errors'  => ($errors === null || $errors === []) ? (object) [] : $errors,
            ]);
    }

    /**
     * Mengambil payload input dari body JSON maupun form POST biasa secara aman.
     *
     * @return array<string, mixed>
     */
    protected function inputPayload(): array
    {
        $json = $this->request->getJSON(true);
        if (is_array($json)) {
            return $json;
        }

        $post = $this->request->getPost();

        return is_array($post) ? $post : [];
    }

    /**
     * Memvalidasi array payload dan langsung mengembalikan Response 422 jika gagal.
     *
     * @param array<string, mixed>                $payload
     * @param array<string, string>               $rules
     * @param array<string, array<string, string>> $messages
     */
    protected function validatePayload(
        array $payload,
        array $rules,
        array $messages = [],
        string $failureMessage = 'Periksa kembali data yang Anda masukkan.',
    ): ?ResponseInterface {
        $validation = Services::validation();
        $validation->reset();
        $validation->setRules($rules, $messages);

        if ($validation->run($payload)) {
            return null;
        }

        return $this->errorResponse($failureMessage, 422, $validation->getErrors());
    }
}
