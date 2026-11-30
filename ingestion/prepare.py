# Förbereder DTCC-filerna för BigQuery
import csv, glob, json, os, re, sys

files = sorted(glob.glob('csv/CFTC_CUMULATIVE_RATES_*.csv'))
os.makedirs('ready', exist_ok=True)
first_header = None

for path in files:
    # Datum från filnamnet, t.ex. ..._2026_10_30.csv -> 2026-10-30
    y, m, d = re.search(r'(\d{4})_(\d{2})_(\d{2})', path).groups()
    report_date = f'{y}-{m}-{d}'

    with open(path, newline='', encoding='utf-8-sig') as src, \
         open(os.path.join('ready', os.path.basename(path)), 'w', newline='', encoding='utf-8') as dst:
        reader = csv.reader(src)
        writer = csv.writer(dst)
        header = next(reader)

        # Kontrollera att alla filer har samma kolumner
        if first_header is None:
            first_header = header
        elif header != first_header:
            sys.exit(f'Avvikande kolumner i {path}')

        writer.writerow(['Report date'] + header)
        for row in reader:
            writer.writerow([report_date] + row)

# Schema: alla kolumner som text, med namn BigQuery accepterar
schema = []
for h in ['Report date'] + first_header:
    name = re.sub(r'[^0-9a-zA-Z]+', '_', h).strip('_').lower()
    schema.append({'name': name, 'type': 'STRING', 'mode': 'NULLABLE'})
json.dump(schema, open('schema.json', 'w'), indent=1)

print(f'{len(files)} filer klara, {len(schema)} kolumner')
