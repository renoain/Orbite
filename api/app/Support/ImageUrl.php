<?php

namespace App\Support;

class ImageUrl
{
    /**
     * Bangun URL gambar dari public ID cloud, dengan fallback ke aset lokal.
     *
     * @param  string|null  $publicId  Path/public ID di provider cloud.
     * @param  string|null  $fallback  Path aset lokal bila CDN belum diset.
     */
    public static function resolve(?string $publicId, ?string $fallback = null): ?string
    {
        $base = config('orbite.image_cdn_base');

        if (is_string($base) && trim($base) !== '' && is_string($publicId) && $publicId !== '') {
            return rtrim($base, '/').'/'.ltrim($publicId, '/');
        }

        return $fallback;
    }
}
