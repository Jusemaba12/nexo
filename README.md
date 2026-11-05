# NEXO

*Your money. Your future. Together.* Inteligencia financiera compartida para un hogar, en Flutter (iOS y Android) con Supabase.

- Decisiones de arquitectura: `docs/ADR/`
- Esquema de la base de datos: `supabase/migrations/` (y su prueba de aislamiento entre hogares en `supabase/tests/`)

```sh
flutter run                                     # modo local, sin servidor
flutter run --dart-define-from-file=env/dev.json  # con Supabase (copiar env/dev.example.json)
```

Calidad: `dart format lib test && dart analyze && flutter test`.
