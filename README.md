# Truco Saint Teresa

**Descargar la app:** [última versión](https://github.com/luzzitomas9-svg/App-Truco/releases/latest) (bajá el archivo `.apk` y abrilo en el celular).

Anotador de truco para Android, compartido entre amigos. Cada uno entra con su cuenta, se une a una
**ronda** (grupo) con un código, y todos ven y cargan los mismos jugadores, equipos, partidas y
estadísticas en tiempo real.

- Partidas a 15, 30 (malas y buenas) o 100 puntos, con o sin flor.
- Anotador con fósforos, en vivo para toda la ronda.
- Perfiles de jugadores, armado de equipos de 1, 2 o 3.
- Estadísticas: ranking de equipos y jugadores, rachas e historial, filtrables por modalidad.
- Botón de actualizar (arriba a la derecha) que busca la última versión publicada.

## Cómo se arma

Hecha en Flutter con Firebase (Authentication + Firestore). Cada push a `main` compila la APK en
GitHub Actions. Si la versión de `pubspec.yaml` es nueva, se publica como Release y el botón de
actualizar de la app la encuentra.

Para sacar una versión nueva: subí el número en `pubspec.yaml` (por ejemplo `1.0.1+2`) y hacé push.

### Configuración que hace falta una sola vez

1. **Firma**: secretos del repositorio `KEYSTORE_BASE64` y `KEYSTORE_PASSWORD` (Settings → Secrets and
   variables → Actions). Sin la firma fija no se publican versiones, porque Android no deja instalar
   una actualización firmada con otra clave.
2. **Firebase**: `android/app/google-services.json` del proyecto `truco-saint-teresa`, con Google y
   Correo/contraseña activados en Authentication, y las reglas de `firestore.rules` publicadas en
   Firestore → Reglas.
3. **Google**: el SHA-1 de la firma cargado en Firebase → Configuración del proyecto → app Android.
4. El repositorio tiene que ser **público** para que tus amigos puedan bajar la APK y para que el botón
   de actualizar encuentre las versiones nuevas.
