#!/usr/bin/env python3
"""Upload the supplied exercise videos to private R2 and link them in Neon.

Processed videos are held in a temporary directory only. They are H.264 MP4s
with no audio. The database stores R2 object keys in trainer_exercise_media.
"""

from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
import uuid
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
ENV_FILE = ROOT / 'backend' / '.env'
DEFAULT_SOURCE = Path('/home/geri/Downloads/videos')

TRAINERS = {
    'melanie': 'bodyfitness.coatza2024@gmail.com',
    'sebas': 'bodyfitness.coatza@gmail.com',
}

# (source filename, trainer key, exercise catalog name)
VIDEOS = [
    ('step up melanie.MOV', 'melanie', 'Subida al cajón'),
    ('step up sebas.MOV', 'sebas', 'Subida al cajón'),
    ('sentadilla libre melanie.MOV', 'melanie', 'Sentadilla libre con barra'),
    ('sentadilla en smith melanie.MOV', 'melanie', 'Sentadilla en máquina Smith'),
    ('sentadilla en smith sebas.mp4', 'sebas', 'Sentadilla en máquina Smith'),
    ('peso muerto melanie.mp4', 'melanie', 'Peso muerto convencional con barra'),
    ('hiptrust en maquina sebas.MOV', 'sebas', 'Hip thrust en máquina'),
    ('extensiones sebas.mov', 'sebas', 'Extensión de piernas en máquina'),
    ('elavacion de talones en maquina melanie.MOV', 'melanie',
     'Elevación de talones en máquina'),
    ('elevacion de talones en maquina sebas.MOV', 'sebas',
     'Elevación de talones en máquina'),
    ('elevacion de talones de pie en maquina sebas.MOV', 'sebas',
     'Elevación de talones de pie en máquina'),
    ('desplantes con barra sebas.mp4', 'sebas', 'Desplante con barra'),
    ('bulgara con mancuerna melanie.MOV', 'melanie',
     'Sentadilla búlgara con mancuernas'),
    ('bulgara con mancuerna sebas.MOV', 'sebas',
     'Sentadilla búlgara con mancuernas'),
    # Closed -> open works the gluteal abductors; open -> closed works the hip adductors.
    ('aductor cerrado abierto melanie.MOV', 'melanie',
     'Abducción de cadera en máquina'),
    ('aductor cerrado abieto sebas.MOV', 'sebas',
     'Abducción de cadera en máquina'),
    ('aductor abierto cerrado sebas.MOV', 'sebas',
     'Aducción de cadera en máquina'),
]


def load_env_file(path: Path) -> None:
    if not path.exists():
        return
    for raw_line in path.read_text().splitlines():
        line = raw_line.strip()
        if line.startswith('export '):
            line = line[len('export '):].lstrip()
        if not line or line.startswith('#') or '=' not in line:
            continue
        key, value = line.split('=', 1)
        key, value = key.strip(), value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in ('"', "'"):
            value = value[1:-1]
        os.environ.setdefault(key, value)


def transcode(source: Path, target: Path) -> None:
    subprocess.run([
        'ffmpeg', '-y', '-hide_banner', '-loglevel', 'error', '-i', str(source),
        '-map', '0:v:0', '-an', '-sn', '-dn',
        '-vf', 'scale=720:720:force_original_aspect_ratio=decrease:force_divisible_by=2',
        '-c:v', 'libx264', '-preset', 'medium', '-crf', '23', '-pix_fmt', 'yuv420p',
        '-map_metadata', '-1', '-movflags', '+faststart', str(target),
    ], check=True)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=DEFAULT_SOURCE,
                        help=f'carpeta con los originales (predeterminada: {DEFAULT_SOURCE})')
    parser.add_argument('--upload', action='store_true',
                        help='subir a R2 y guardar las asociaciones en Neon')
    args = parser.parse_args()

    load_env_file(ENV_FILE)
    if shutil.which('ffmpeg') is None:
        print('Falta ffmpeg. Instálalo antes de continuar.', file=sys.stderr)
        return 2

    missing_files = [name for name, _, _ in VIDEOS if not (args.source / name).is_file()]
    if missing_files:
        print('No encontré estos archivos en', args.source, file=sys.stderr)
        for name in missing_files:
            print(f'  - {name}', file=sys.stderr)
        return 2

    required = ['DATABASE_URL']
    if args.upload:
        required += [
            'MUSKL_R2_ACCOUNT_ID', 'MUSKL_R2_ACCESS_KEY_ID',
            'MUSKL_R2_SECRET_ACCESS_KEY', 'MUSKL_R2_PRIVATE_BUCKET',
        ]
    missing_env = [key for key in required if not os.getenv(key, '').strip()]
    if missing_env:
        print('Faltan estas variables en backend/.env: ' + ', '.join(missing_env),
              file=sys.stderr)
        return 2

    import psycopg

    with psycopg.connect(os.environ['DATABASE_URL'], connect_timeout=15) as conn:
        with conn.cursor() as cur:
            trainer_ids: dict[str, str] = {}
            trainer_gym_ids: dict[str, str] = {}
            for trainer_key, email in TRAINERS.items():
                cur.execute("""SELECT id::text, gym_id::text FROM users
                    WHERE lower(email) = lower(%s) AND role = 'trainer'::muskl_role
                      AND status = 'active'::account_status""", (email,))
                row = cur.fetchone()
                if row is None:
                    print(f'No encontré al entrenador activo: {email}', file=sys.stderr)
                    return 2
                trainer_ids[trainer_key] = row[0]
                trainer_gym_ids[trainer_key] = row[1]

            exercise_ids: dict[str, str] = {}
            for _, _, exercise_name in VIDEOS:
                if exercise_name in exercise_ids:
                    continue
                cur.execute("""SELECT id::text FROM exercise_catalog
                    WHERE name = %s AND active""", (exercise_name,))
                row = cur.fetchone()
                if row is None:
                    print(f'Falta el ejercicio del catálogo: {exercise_name}',
                          file=sys.stderr)
                    return 2
                exercise_ids[exercise_name] = row[0]

            targets = [(trainer_ids[t], exercise_ids[e]) for _, t, e in VIDEOS]
            cur.execute("""SELECT trainer_id::text, exercise_catalog_id::text
                FROM trainer_exercise_media
                WHERE (trainer_id, exercise_catalog_id) IN (SELECT * FROM unnest(%s::uuid[], %s::uuid[]))""",
                ([t for t, _ in targets], [e for _, e in targets]))
            existing = cur.fetchall()
            if existing:
                print('Ya hay videos asociados a algunos ejercicios; no reemplazaré ninguno.',
                      file=sys.stderr)
                for trainer_id, exercise_id in existing:
                    print(f'  trainer={trainer_id} ejercicio={exercise_id}', file=sys.stderr)
                return 2

    if not args.upload:
        print(f'Validación correcta: {len(VIDEOS)} videos, sin audio al procesarlos.')
        print('Entrenadores, ejercicios y ausencia de videos previos verificados en Neon.')
        print('Para subirlos: añade las 4 variables MUSKL_R2_* a backend/.env y ejecuta con --upload.')
        return 0

    import boto3
    from botocore.config import Config

    account_id = os.environ['MUSKL_R2_ACCOUNT_ID'].strip()
    bucket = os.environ['MUSKL_R2_PRIVATE_BUCKET'].strip()
    s3 = boto3.client(
        's3', endpoint_url=f'https://{account_id}.r2.cloudflarestorage.com',
        aws_access_key_id=os.environ['MUSKL_R2_ACCESS_KEY_ID'].strip(),
        aws_secret_access_key=os.environ['MUSKL_R2_SECRET_ACCESS_KEY'].strip(),
        region_name='auto', config=Config(retries={'max_attempts': 3}),
    )
    uploaded: list[str] = []
    rows_to_insert: list[tuple[str, str, str]] = []
    try:
        with tempfile.TemporaryDirectory(prefix='muskl-video-upload-') as temp_dir:
            for index, (filename, trainer_key, exercise_name) in enumerate(VIDEOS, 1):
                source = args.source / filename
                encoded = Path(temp_dir) / f'{index:02d}.mp4'
                transcode(source, encoded)
                trainer_id = trainer_ids[trainer_key]
                exercise_id = exercise_ids[exercise_name]
                gym_id = trainer_gym_ids[trainer_key]
                object_key = (f'exercise-media/{gym_id}/{trainer_id}/{exercise_id}/'
                              f'{uuid.uuid4().hex}.mp4')
                s3.upload_file(str(encoded), bucket, object_key, ExtraArgs={
                    'ContentType': 'video/mp4',
                    'CacheControl': 'private, no-store',
                })
                head = s3.head_object(Bucket=bucket, Key=object_key)
                if head['ContentLength'] != encoded.stat().st_size:
                    raise RuntimeError(f'La verificación de carga falló para {filename}.')
                uploaded.append(object_key)
                rows_to_insert.append((trainer_id, exercise_id, f'r2://{object_key}'))
                print(f'[{index}/{len(VIDEOS)}] Subido: {exercise_name} · {trainer_key}')

        with psycopg.connect(os.environ['DATABASE_URL'], connect_timeout=15) as conn:
            with conn.cursor() as cur:
                cur.executemany("""INSERT INTO trainer_exercise_media
                    (trainer_id, exercise_catalog_id, media_key, media_mime)
                    VALUES (%s, %s, %s, 'video/mp4')""", rows_to_insert)
        print(f'Listo: {len(rows_to_insert)} videos en R2 y asociados en Neon.')
        return 0
    except Exception as exc:
        for key in uploaded:
            try:
                s3.delete_object(Bucket=bucket, Key=key)
            except Exception:
                print('Aviso: no pude borrar un objeto tras fallar la importación.',
                      file=sys.stderr)
        print(f'No se completó la carga; limpié los objetos subidos: {exc}',
              file=sys.stderr)
        return 1


if __name__ == '__main__':
    raise SystemExit(main())
