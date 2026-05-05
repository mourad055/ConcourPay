<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use App\Contracts\AgregateurInterface;
use App\Contracts\SMSInterface;
use App\Contracts\PDFInterface;
use App\Adapters\AgregateurAdapter;
use App\Adapters\SMSAdapter;
use App\Adapters\PDFAdapter;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(AgregateurInterface::class, AgregateurAdapter::class);
        $this->app->bind(SMSInterface::class, SMSAdapter::class);
        $this->app->bind(PDFInterface::class, PDFAdapter::class);
    }

    public function boot(): void
    {
    }
}
