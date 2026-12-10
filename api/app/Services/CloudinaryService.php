<?php

namespace App\Services;

use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Http;
use RuntimeException;

class CloudinaryService
{
    public function isConfigured(): bool
    {
        return filled($this->cloudName())
            && filled($this->apiKey())
            && filled($this->apiSecret());
    }

    public function upload(string $filePath, ?string $publicId = null, ?string $folder = null): array
    {
        if (! is_file($filePath)) {
            throw new RuntimeException("File tidak ditemukan: {$filePath}");
        }

        $params = $this->signedParams($publicId, $folder);

        $response = Http::timeout(60)
            ->attach('file', fopen($filePath, 'r'), basename($filePath))
            ->post($this->uploadEndpoint(), $params);

        return $this->decode($response);
    }

    public function uploadFromUrl(string $url, ?string $publicId = null, ?string $folder = null): array
    {
        $params = $this->signedParams($publicId, $folder);
        $params['file'] = $url;

        $response = Http::asForm()
            ->timeout(60)
            ->post($this->uploadEndpoint(), $params);

        return $this->decode($response);
    }

    public function url(?string $publicId): ?string
    {
        if (! is_string($publicId) || trim($publicId) === '') {
            return null;
        }

        $base = config('orbite.image_cdn_base');

        if (! is_string($base) || trim($base) === '') {
            $base = $this->deliveryBase();
        }

        if (! is_string($base) || trim($base) === '') {
            return null;
        }

        return rtrim($base, '/').'/'.ltrim($publicId, '/');
    }

    private function signedParams(?string $publicId, ?string $folder): array
    {
        if (! $this->isConfigured()) {
            throw new RuntimeException('Cloudinary belum dikonfigurasi. Isi CLOUDINARY_CLOUD_NAME, CLOUDINARY_API_KEY, dan CLOUDINARY_API_SECRET di .env.');
        }

        $params = ['timestamp' => time()];

        if (filled($publicId)) {
            $params['public_id'] = $publicId;
        }

        if (filled($folder)) {
            $params['folder'] = $folder;
        }

        $params['signature'] = $this->signature($params);
        $params['api_key'] = $this->apiKey();

        return $params;
    }

    private function signature(array $params): string
    {
        ksort($params);

        $pairs = [];

        foreach ($params as $key => $value) {
            if ($value === null || $value === '') {
                continue;
            }

            $pairs[] = $key.'='.$value;
        }

        return sha1(implode('&', $pairs).$this->apiSecret());
    }

    private function decode(Response $response): array
    {
        if ($response->failed()) {
            $message = $response->json('error.message') ?? $response->body();

            throw new RuntimeException('Upload Cloudinary gagal: '.$message);
        }

        return $response->json();
    }

    private function uploadEndpoint(): string
    {
        return "https://api.cloudinary.com/v1_1/{$this->cloudName()}/image/upload";
    }

    private function deliveryBase(): ?string
    {
        if (! filled($this->cloudName())) {
            return null;
        }

        return "https://res.cloudinary.com/{$this->cloudName()}/image/upload/f_auto,q_auto";
    }

    private function cloudName(): ?string
    {
        return config('orbite.cloudinary.cloud_name');
    }

    private function apiKey(): ?string
    {
        return config('orbite.cloudinary.api_key');
    }

    private function apiSecret(): ?string
    {
        return config('orbite.cloudinary.api_secret');
    }
}
