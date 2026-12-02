<!doctype html>
<html lang="kab">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tamurt n Leqbayel - INF1085</title>
<style>
  body { font-family: system-ui, sans-serif; max-width: 820px; margin: 40px auto; padding: 0 16px; color: #1d2733; line-height: 1.6; }
  h1 { color: #0b5d8a; margin-bottom: 2px; }
  .sub { color: #5a6b7b; margin-top: 0; }
  h2 { color: #0b5d8a; border-bottom: 2px solid #eef4f8; padding-bottom: 4px; margin-top: 28px; }
  table { border-collapse: collapse; width: 100%; margin-top: 10px; }
  th, td { border: 1px solid #cfd8e0; padding: 6px 10px; text-align: left; }
  th { background: #eef4f8; }
  footer { margin-top: 32px; color: #5a6b7b; font-size: .9em; border-top: 1px solid #eef4f8; padding-top: 10px; }
  .src { color: #8a9aa8; font-size: .85em; }
</style>
</head>
<body>
<h1>Tamurt n Leqbayel</h1>
<p class="sub">Asebter n teqbaylit - servi s Nginx + PHP-FPM, isalli-ines ttwaksen seg yiwet n taɣbalut SQLite - Salma Baali (300158383)</p>

<h2>Tazwart</h2>
<p>Tamurt n Leqbayel d tamnaḍt i yellan deg ugafa n Lezzayer, ger yill Agrakal d idurar n Jerjer. Imezdaɣ-is ttmeslayen taqbaylit, yiwet n tutlayt tamaziɣt.</p>

<h2>Akal <span class="src">(taɣbalut : SQLite - /var/www/html/kabylie.db)</span></h2>
<p>Tamnaḍt-a tedder deg idurar. Adrar ameqqran d Tamgut n Lalla Xedduja deg idurar n Jerjer. Timdinin timeqqranin d Tizi Wezzu, Bgayet d Tubiret.</p>
<table>
<tr><th>Taɣult</th><th>Isalli</th></tr>
<?php
$dbPath = '/var/www/html/kabylie.db';
try {
    $pdo = new PDO('sqlite:' . $dbPath);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $rows = $pdo->query('SELECT tazult, isalli FROM akal ORDER BY id');
    foreach ($rows as $r) {
        printf("<tr><td>%s</td><td>%s</td></tr>\n",
            htmlspecialchars($r['tazult'], ENT_QUOTES, 'UTF-8'),
            htmlspecialchars($r['isalli'], ENT_QUOTES, 'UTF-8'));
    }
} catch (Exception $e) {
    echo '<tr><td colspan="2">Azgen : ur izmir ara ad yeldi taɣbalut SQLite (' .
        htmlspecialchars($e->getMessage(), ENT_QUOTES, 'UTF-8') . ')</td></tr>';
}
?>
</table>

<h2>Amezruy</h2>
<p>Leqbayel d imaziɣen iqburen n Tefriqt n ugafa. Deg umezruy, ṭṭfen idurar-nsen yerna ḥarben ɣef tlelli-nsen mgal aṭas n igelliden i d-yusan.</p>

<h2>Tutlayt</h2>
<p>Taqbaylit d tantala n tmaziɣt, tura s usekkil alatini. Deg useggas 2002, tamaziɣt tuɣal d tutlayt taɣelnawt deg Lezzayer, syen deg 2016 tuɣal d tutlayt tunṣibt.</p>

<h2>Idles</h2>
<p>Leqbayel sɛan idles d ameqqran: cci (am Idir d Lwennas Maɛtub), tazlit, isefra d tmeɣriwin. Tameɣra n Yennayer, i d aseggas amaziɣ, d yiwen wass ameqqran i ttmeɣriwin yal aseggas ɣef wass wis 12 n yennayer.</p>

<footer>Asebter dynamic yettwasfeɣ s Nginx + PHP-FPM, tabla "akal" tettwaɣra seg SQLite - asenqed: systemctl is-active nginx php8.2-fpm</footer>
</body>
</html>
