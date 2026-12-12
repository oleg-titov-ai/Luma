[English](README.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md)

# Luma

**Más luz. Menos aplicación.**

Una pequeña utilidad nativa para la barra de menús de macOS que aprovecha el margen EDR disponible de la pantalla.

![Luma](docs/assets/hero.png)

Con poco margen EDR, Máximo nunca solicita menos ganancia que Moderado.

## Descargar e instalar

**No necesitas Terminal ni Xcode** para usar la aplicación.

1. [Descarga Luma.zip](https://github.com/oleg-titov-ai/Luma/releases/latest/download/Luma.zip).
2. Haz doble clic en el ZIP para extraer **Luma.app**.
3. Arrastra **Luma.app** a **Aplicaciones**.
4. Abre Luma desde Aplicaciones. No aparece una ventana principal ni un icono en el Dock.
5. Haz clic en el **sol de la barra de menús, arriba a la derecha**.
6. Elige **Moderado** o **Máximo**. El menú se cierra y Luma sigue funcionando.
7. **Apagar** restaura el brillo normal y mantiene la aplicación abierta. **Apagar y salir** la cierra por completo.
8. Mantén activado **Abrir al iniciar sesión** para el inicio automático. Si aparece una opción para permitirlo en Ajustes, ábrela y confirma.

**Idioma:** el primer inicio usa el idioma del sistema. En **Idioma** puedes elegir español, inglés, ruso, alemán o **Idioma del sistema**. Se guardan el idioma, el modo y el estado apagado.

**Actualizar:** cierra Luma desde su menú, descarga el ZIP nuevo, sustituye Luma.app en Aplicaciones y vuelve a abrirla. Se conservan las preferencias.

**Desinstalar:** desactiva el inicio automático, cierra Luma y mueve Luma.app a la Papelera.

### Si macOS no permite abrir Luma

Esta versión tiene una firma local y no está notarizada por Apple. Al abrirla por primera vez, macOS puede indicar que no se puede verificar al desarrollador o comprobar si contiene software malicioso. Si confías en tu copia descargada de Luma, permite únicamente esta aplicación:

1. Intenta abrir **Luma.app** desde Aplicaciones y cierra el aviso.
2. Abre ** → Ajustes del Sistema → Privacidad y seguridad**.
3. Baja hasta el apartado de seguridad y pulsa **Abrir igualmente** junto al mensaje sobre Luma.
4. Confirma con Touch ID o la contraseña de tu usuario del Mac, si se solicita, y después pulsa **Abrir** en la confirmación.
5. Busca el sol en la barra de menús: Luma no tiene una ventana principal.

Si no aparece Abrir igualmente, intenta abrir Luma.app otra vez y vuelve a Ajustes. No desactives la protección general de macOS. Estos pasos son para un desarrollador no verificado; un aviso de malware detectado requiere una comprobación aparte.

[Instrucciones de Apple](https://support.apple.com/es-es/102445).

![Ilustración del menú de Luma](docs/assets/menu-overview.png)

*Ilustración en inglés, no una comparación del brillo medido.*

## Atajos de teclado y actualizaciones

⌃⌥⌘1 — Moderado, ⌃⌥⌘2 — Máximo, ⌃⌥⌘0 — Apagar. Mantén pulsadas Control, Opción y Comando y pulsa un número de la fila superior. Los atajos funcionan en otras apps mientras Luma está en ejecución. Puedes desactivarlos en «Atajos de teclado». Si están ocupados, libera las combinaciones y vuelve a activarlas.

«Buscar actualizaciones…» consulta GitHub solo cuando lo solicitas. Si hay una versión nueva, abre la página de la versión, descarga Luma.zip e instálala manualmente.

## Funciones y requisitos

- Moderado: ganancia lineal fija de 1,6.
- Máximo: brillo adicional dentro de las capacidades de la pantalla.
- Apagar sin salir; inicio automático y cuatro idiomas.
- **👉 Acerca de…** con versión, GitHub, dirección de donaciones y QR.
- Sin cuentas, suscripciones, telemetría, captura de pantalla ni dependencias de paquetes en la app.

**macOS 13+, Intel o Apple Silicon y una pantalla compatible con EDR.**

La pantalla integrada del MacBook Air M1 no es XDR. Luma no puede superar su límite físico. Sin una pantalla EDR, los modos se desactivan y Compatibilidad de pantallas explica el motivo. Los monitores externos se comprueban por separado. El nombre MacBook Pro no garantiza por sí solo compatibilidad EDR. No añade margen a una pantalla solo SDR. El control de brillo del sistema sigue influyendo. macOS determina el límite real; los factores no son nits medidos. Probado localmente en un MacBook Pro con M1 Max, sin mediciones fotométricas.

## Apoya al autor

Luma es gratuita. Puedes donar la cantidad que quieras, de forma totalmente voluntaria 🙂. No hay funciones de pago.

**USDT · red TRON (TRC20)**

```text
TXY5EkZb6KJMwwAPo1B7CxbcmP6mvu6KFf
```

<img src="docs/assets/donate-tron.png" width="180" alt="QR de la dirección para donaciones TRC20">

El QR contiene solo la dirección. Selecciona **USDT en TRON (TRC20)** y comprueba la dirección. También puedes copiarla desde **👉 Acerca de…**.

## Compilar el código

Para desarrolladores: Xcode / Command Line Tools, sin dependencias de paquetes.

```sh
git clone https://github.com/oleg-titov-ai/Luma.git
cd Luma
./scripts/build.sh
open Luma.app
```

El script genera Luma.app y Luma.zip y verifica la firma ad-hoc local. La app no está notarizada por Apple. [Compilaciones de GitHub](https://github.com/oleg-titov-ai/Luma/actions).

[Pruebas](docs/TESTING.md) · [Cambios](CHANGELOG.md) · [Contribuir](CONTRIBUTING.md) · [Licencia MIT](LICENSE)

Por [Oleg Titov](https://github.com/oleg-titov-ai). Gracias a [BrightIntosh](https://github.com/niklasr22/BrightIntosh) por documentar la técnica EDR multiply-overlay. Luma es independiente y no está afiliada a Vivid, BrightIntosh ni Apple.
