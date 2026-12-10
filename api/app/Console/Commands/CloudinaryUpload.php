<?php

namespace App\Console\Commands;

use App\Models\Planet;
use App\Services\CloudinaryService;
use Illuminate\Console\Command;
use Throwable;

class CloudinaryUpload extends Command
{
    protected $signature = 'cloudinary:upload
        {file : Path file lokal atau URL gambar}
        {--public-id= : Public ID Cloudinary (default: nama file)}
        {--folder= : Folder Cloudinary (default dari config)}
        {--planet= : ID, urutan, atau nama planet yang image_url-nya diperbarui}
        {--layer= : Nama lapisan interior yang image_url-nya diperbarui}';

    protected $description = 'Upload gambar ke Cloudinary lalu simpan URL-nya ke database';

    public function handle(CloudinaryService $cloudinary): int
    {
        $file = $this->argument('file');
        $publicId = $this->option('public-id') ?: $this->defaultPublicId($file);
        $folder = $this->option('folder') ?: config('orbite.cloudinary.folder');

        try {
            $result = str_starts_with($file, 'http://') || str_starts_with($file, 'https://')
                ? $cloudinary->uploadFromUrl($file, $publicId, $folder)
                : $cloudinary->upload($file, $publicId, $folder);
        } catch (Throwable $e) {
            $this->error($e->getMessage());

            return self::FAILURE;
        }

        $url = $result['secure_url'] ?? null;

        if (! $url) {
            $this->error('Cloudinary tidak mengembalikan secure_url.');

            return self::FAILURE;
        }

        $this->info('public_id: '.($result['public_id'] ?? $publicId));
        $this->info('url: '.$url);

        $planetRef = $this->option('planet');

        if (! $planetRef) {
            return self::SUCCESS;
        }

        $planet = Planet::query()
            ->where('id', $planetRef)
            ->orWhere('order', $planetRef)
            ->orWhere('name', $planetRef)
            ->first();

        if (! $planet) {
            $this->error('Planet tidak ditemukan: '.$planetRef);

            return self::FAILURE;
        }

        $layerName = $this->option('layer');

        if ($layerName) {
            $layer = $planet->interiorLayers()->where('layer_name', $layerName)->first();

            if (! $layer) {
                $this->error("Lapisan {$layerName} tidak ditemukan untuk planet {$planet->name}.");

                return self::FAILURE;
            }

            $layer->update(['image_url' => $url]);
            $this->info("interior_layers {$planet->name} / {$layerName} diperbarui.");

            return self::SUCCESS;
        }

        $planet->update(['image_url' => $url]);
        $this->info("planets {$planet->name} diperbarui.");

        return self::SUCCESS;
    }

    private function defaultPublicId(string $file): string
    {
        $path = str_contains($file, '://')
            ? (parse_url($file, PHP_URL_PATH) ?: $file)
            : $file;

        return pathinfo(basename($path), PATHINFO_FILENAME);
    }
}
