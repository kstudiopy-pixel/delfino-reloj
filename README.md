# Delfino Reloj

App iPhone de Delfino para el smartwatch Ultra compatible con HryFine.

## Qué hace
- Busca el reloj por nombre `Ultra` o por la firma Bluetooth HryFine `12 34`.
- Se conecta por Nordic UART (`6E400001` / escritura `6E400002`).
- Se vincula con el ID `DE1F1000`.
- Apaga la vibración.
- Manda mensajes cortos a la pantalla del reloj.
- Lee la batería del reloj.
- Icono y pantalla principal con la cara de Delfino, negro y naranja K Studio.

## IPA desde GitHub, sin Mac propia
En GitHub: **Actions → Build Delfino unsigned IPA → Run workflow**. Al terminar, descargar el artefacto `DelfinoReloj-unsigned-ipa`. Ese IPA se firma e instala en el iPhone con SideStore o AltStore usando tu Apple ID gratuito; la firma gratuita vence cada 7 días y se renueva desde SideStore/AltStore. Activar también **Modo de desarrollador** en el iPhone.

## Cómo compilar
En una Mac moderna con Xcode:

```bash
brew install xcodegen
xcodegen generate
open DelfinoReloj.xcodeproj
```

En Xcode: elegir tu equipo de firma, conectar el iPhone y tocar Run.

Antes de probar, desconectar el Ultra de HryFine, porque el reloj acepta una conexión principal por vez.

## Pendiente para versión completa
- Instalarla en el iPhone de Mateos con firma Apple.
- Leer pasos, sueño y frecuencia cardíaca para cambiar estados solo.
- Cambiar la esfera según el estado.

## Instalar en el iPhone (SideStore/AltStore)
1. Descargar el IPA desde GitHub Actions.
2. En el iPhone: Ajustes → Privacidad y seguridad → Modo de desarrollador → activar y reiniciar.
3. Abrir SideStore o AltStore, iniciar sesión con tu Apple ID gratuito e instalar el IPA.
4. Desconectar el Ultra de HryFine antes de abrir Delfino, porque el reloj acepta una conexión principal por vez.
5. La firma gratuita vence cada 7 días: renovarla desde SideStore/AltStore con el iPhone y la computadora en la misma Wi-Fi, según el método elegido.
