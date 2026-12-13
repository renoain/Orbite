<?php

namespace Database\Seeders;

use App\Models\Planet;
use Illuminate\Database\Seeder;
use RuntimeException;

class PlanetSeeder extends Seeder
{
    /**
     * Nama Inggris di CSV => id, nama Indonesia, dan urutan dari Matahari.
     *
     * @var array<string, array{id: string, name_id: string, order: int}>
     */
    private const META = [
        'Mercury' => ['id' => 'mercury', 'name_id' => 'Merkurius', 'order' => 1],
        'Venus' => ['id' => 'venus', 'name_id' => 'Venus', 'order' => 2],
        'Earth' => ['id' => 'earth', 'name_id' => 'Bumi', 'order' => 3],
        'Mars' => ['id' => 'mars', 'name_id' => 'Mars', 'order' => 4],
        'Jupiter' => ['id' => 'jupiter', 'name_id' => 'Jupiter', 'order' => 5],
        'Saturn' => ['id' => 'saturn', 'name_id' => 'Saturnus', 'order' => 6],
        'Uranus' => ['id' => 'uranus', 'name_id' => 'Uranus', 'order' => 7],
        'Neptune' => ['id' => 'neptune', 'name_id' => 'Neptunus', 'order' => 8],
    ];

    /**
     * Deskripsi panjang per planet untuk halaman detail.
     *
     * @var array<string, string>
     */
    private const DESCRIPTIONS = [
        'mercury' => 'Merkurius adalah planet terkecil di Tata Surya dan yang paling dekat dengan Matahari, berjarak sekitar 58 juta km. Permukaannya dipenuhi kawah mirip Bulan karena atmosfernya nyaris tidak ada, sehingga tidak mampu menahan panas. Suhu di sisi siang bisa mencapai 430°C, sementara sisi malam turun hingga -180°C. Planet ini memiliki inti besi yang besar, sekitar 85% radiusnya, dan menyelesaikan satu orbit hanya dalam 88 hari.',
        'venus' => 'Venus berukuran hampir sama dengan Bumi dan menjadi planet terpanas dengan suhu permukaan rata-rata 465°C. Atmosfernya didominasi karbon dioksida sekitar 96,5% dan awan asam sulfat yang memerangkap panas lewat efek rumah kaca ekstrem. Venus berputar sangat lambat dan berlawanan arah, sehingga satu hari di Venus lebih panjang daripada satu tahunnya. Tekanan di permukaannya sekitar 92 kali tekanan Bumi.',
        'earth' => 'Bumi adalah satu-satunya planet yang diketahui menampung kehidupan, dengan atmosfer kaya nitrogen dan oksigen. Sekitar 71% permukaannya tertutup air, dan lempeng tektoniknya terus bergerak membentuk gunung serta benua. Inti besi-nikel yang cair menghasilkan medan magnet yang melindungi planet dari radiasi Matahari. Jaraknya sekitar 150 juta km dari Matahari dan hanya memiliki satu satelit alami, yaitu Bulan.',
        'mars' => 'Mars dijuluki Planet Merah karena permukaannya kaya besi oksida yang berdebu. Di sana berdiri Olympus Mons, gunung berapi tertinggi di Tata Surya dengan tinggi sekitar 22 km. Atmosfernya tipis dan didominasi karbon dioksida, sehingga suhu rata-rata hanya sekitar -60°C. Mars memiliki dua bulan kecil, Phobos dan Deimos, serta jejak air yang pernah mengalir di masa lalu.',
        'jupiter' => 'Jupiter adalah planet terbesar di Tata Surya, dengan diameter sekitar 143.000 km dan massa lebih dari dua kali gabungan semua planet lain. Sebagian besar tubuhnya berupa hidrogen dan helium, tanpa permukaan padat yang jelas. Bintik Merah Besar adalah badai raksasa yang telah berlangsung ratusan tahun dan lebih besar dari Bumi. Jupiter memiliki medan magnet terkuat dan lebih dari 90 bulan, termasuk empat bulan besar Galileo.',
        'saturn' => 'Saturnus terkenal karena sistem cincinnya yang tersusun dari miliaran bongkahan es dan batuan. Planet gas ini sebagian besar terdiri dari hidrogen dan helium, dengan kepadatan rata-rata lebih rendah daripada air. Cincinnya membentang hingga 282.000 km dari pusat planet, meski tebalnya hanya puluhan meter di beberapa bagian. Saturnus memiliki lebih dari 100 bulan, dan Titan menjadi satu-satunya bulan dengan atmosfer tebal.',
        'uranus' => 'Uranus adalah planet es raksasa yang berotasi miring hampir 98 derajat, seolah menggelinding di sepanjang orbitnya. Warna biru-hijaunya berasal dari metana di atmosfer yang menyerap cahaya merah. Suhu atmosfer teratasnya sangat dingin, mencapai sekitar -224°C, menjadikannya salah satu planet terdingin. Uranus dikelilingi cincin tipis dan memiliki 27 bulan yang telah diketahui.',
        'neptune' => 'Neptunus adalah planet terjauh dari Matahari, berjarak sekitar 4,5 miliar km. Atmosfernya didominasi hidrogen, helium, dan metana yang memberi warna biru pekat. Planet ini memiliki angin tercepat di Tata Surya, yang dapat mencapai 2.100 km/jam. Neptunus ditemukan melalui perhitungan matematis sebelum diamati langsung dengan teleskop, dan memiliki 14 bulan.',
    ];

    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $path = database_path('seeders/data/planets_updated.csv');

        if (! is_file($path)) {
            throw new RuntimeException("Dataset tidak ditemukan: {$path}");
        }

        $handle = fopen($path, 'r');

        if ($handle === false) {
            throw new RuntimeException("Gagal membuka dataset: {$path}");
        }

        try {
            $headers = fgetcsv($handle);

            if ($headers === false) {
                throw new RuntimeException('Dataset CSV kosong.');
            }

            $headers = array_map(
                fn ($header) => trim(preg_replace('/^\xEF\xBB\xBF/', '', (string) $header)),
                $headers,
            );

            while (($values = fgetcsv($handle)) !== false) {
                if ($values === [null] || count($values) === 0) {
                    continue;
                }

                $values = array_slice($values, 0, count($headers));
                $row = array_combine($headers, array_pad($values, count($headers), null));
                $name = trim((string) $this->column($row, 'Planet'));
                $meta = self::META[$name] ?? null;

                if ($meta === null) {
                    continue;
                }

                $diameterKm = (int) round($this->number($row, 'Diameter'));
                $surfaceGravity = $this->number($row, 'Surface Gravity');
                $meanTemperature = $this->number($row, 'Mean Temperature');
                $moons = (int) round($this->number($row, 'Number of Moons'));
                $distance = $this->number($row, 'Distance from Sun');
                $dayLength = $this->number($row, 'Length of Day');
                $orbitalPeriod = (int) round($this->number($row, 'Orbital Period'));
                $surfaceFeatures = trim((string) $this->column($row, 'Surface Features'));
                $atmosphere = trim((string) $this->column($row, 'Atmospheric Composition'));

                // Kolom `gravity` di aplikasi memakai skala Bumi (x g), sedangkan
                // dataset memakai m/s^2. Bagi dengan gravitasi Bumi (9.81 m/s^2).
                $gravity = round($surfaceGravity / 9.81, 2);

                $image = 'assets/textures/'.$meta['id'].'.jpg';
                $description = self::DESCRIPTIONS[$meta['id']] ?? sprintf(
                    '%s memiliki diameter %s km dengan gravitasi permukaan %s m/s^2. Jaraknya sekitar %s juta km dari Matahari dan memiliki %d bulan.',
                    $meta['name_id'],
                    number_format($diameterKm, 0, ',', '.'),
                    $this->formatNumber($surfaceGravity),
                    $this->formatNumber($distance),
                    $moons,
                );

                Planet::updateOrCreate(
                    ['order' => $meta['order']],
                    [
                        'name' => $name,
                        'name_id' => $meta['name_id'],
                        'description' => $description,
                        'fun_fact' => sprintf('Atmosfer: %s. Permukaan: %s.', $atmosphere, $surfaceFeatures),
                        'image_url' => $image,
                        'texture_url' => $image,
                        'distance' => $distance,
                        'diameter_km' => $diameterKm,
                        'day_length_hours' => $dayLength,
                        'orbital_period_days' => $orbitalPeriod,
                        'moons' => $moons,
                        'gravity' => $gravity,
                        'mean_temperature_c' => $meanTemperature,
                    ],
                );
            }
        } finally {
            fclose($handle);
        }
    }

    /**
     * Ambil nilai kolom berdasarkan awalan header (tahan terhadap beda spasi).
     */
    private function column(array $row, string $prefix): ?string
    {
        foreach ($row as $key => $value) {
            if (str_starts_with(strtolower(trim((string) $key)), strtolower($prefix))) {
                return $value === null ? null : (string) $value;
            }
        }

        return null;
    }

    private function number(array $row, string $prefix): float
    {
        $value = $this->column($row, $prefix);

        if ($value === null || trim($value) === '') {
            return 0.0;
        }

        return (float) str_replace([' ', ','], '', trim($value));
    }

    private function formatNumber(float $value): string
    {
        return rtrim(rtrim(number_format($value, 2, ',', '.'), '0'), ',');
    }
}
