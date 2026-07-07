<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class NotificationSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        \App\Models\Notification::create([
            'user_id' => null, // Global notification
            'title' => 'Artikel Baru!',
            'message' => 'Edukasi Pengolahan Minyak Jelantah kini tersedia di EcoOil Academy. Yuk baca sekarang!',
            'type' => 'article'
        ]);
    }
}
