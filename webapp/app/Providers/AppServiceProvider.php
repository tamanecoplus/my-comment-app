<?php

namespace App\Providers;

use Google\Cloud\Storage\StorageClient;
use Illuminate\Filesystem\FilesystemAdapter;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\ServiceProvider;
use League\Flysystem\Filesystem;
use League\Flysystem\GoogleCloudStorage\GoogleCloudStorageAdapter;
use League\Flysystem\GoogleCloudStorage\VisibilityConverter;
use League\Flysystem\Visibility;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        Storage::extend('gcs', function ($app, $config) {
            $client = new StorageClient();
            $bucket = $client->bucket($config['bucket']);

            // Uniform Bucket-Level Access 有効のため ACL を設定しない。
            // 公開制御はバケット IAM（allUsers: objectViewer）で行う。
            $visibilityConverter = new class implements VisibilityConverter {
                public function visibilityToAcl(string $visibility): string
                {
                    return ''; // predefinedAcl を設定しない
                }

                public function aclToVisibility(array $acl): string
                {
                    return Visibility::PUBLIC;
                }

                public function defaultForDirectories(): string
                {
                    return Visibility::PUBLIC;
                }
            };

            $adapter = new GoogleCloudStorageAdapter(
                $bucket,
                $config['path_prefix'] ?? '',
                $visibilityConverter,
            );

            return new FilesystemAdapter(
                new Filesystem($adapter, ['visibility' => $config['visibility'] ?? 'public']),
                $adapter,
                $config,
            );
        });
    }
}
