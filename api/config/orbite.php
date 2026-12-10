<?php

$cloudinaryCloudName = env('CLOUDINARY_CLOUD_NAME');

return [
    'image_cdn_base' => env('IMAGE_CDN_BASE') ?: ($cloudinaryCloudName
        ? "https://res.cloudinary.com/{$cloudinaryCloudName}/image/upload/f_auto,q_auto"
        : null),

    'cloudinary' => [
        'cloud_name' => $cloudinaryCloudName,
        'api_key' => env('CLOUDINARY_API_KEY'),
        'api_secret' => env('CLOUDINARY_API_SECRET'),
        'folder' => env('CLOUDINARY_FOLDER', 'orbite'),
    ],
];