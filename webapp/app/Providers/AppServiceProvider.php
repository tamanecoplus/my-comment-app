<?php

namespace App\Providers;

use Google\Cloud\Storage\StorageClient;
use Illuminate\Filesystem\FilesystemAdapter;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\ServiceProvider;
use League\Flysystem\Filesystem;
use League\Flysystem\GoogleCloudStorage\GoogleCloudStorageAdapter;
use League\Flysystem\GoogleCloudStorage\UniformBucketLevelAccessVisibility;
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
            $adapter = new GoogleCloudStorageAdapter(
                $bucket,
                $config['path_prefix'] ?? '',
                new UniformBucketLevelAccessVisibility(),
                Visibility::PUBLIC,
            );

            return new class(new Filesystem($adapter), $adapter, $config) extends FilesystemAdapter {
                public function url($path): string
                {
                    return rtrim($this->config['url'], '/') . '/' . ltrim($path, '/');
                }
            };
        });
    }
}
