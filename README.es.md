<p align="center">
  <img src="Resources/Seven.png" width="96" height="96" alt="Seven" />
</p>

<h1 align="center">Seven</h1>

<p align="center">
  <strong>Una app nativa en la barra de menús de macOS para traducción con IA.</strong>
</p>

<p align="center">
  <a href="https://github.com/jqtmviyu/Seven/releases/latest"><img src="https://img.shields.io/github/v/release/jqtmviyu/Seven?label=Latest%20Release" alt="Latest Release" /></a>
  <a href="https://github.com/jqtmviyu/Seven/releases"><img src="https://img.shields.io/github/downloads/jqtmviyu/Seven/total?label=Downloads" alt="Downloads" /></a>
  <img src="https://img.shields.io/badge/macOS_14%2B-Apple_Silicon_%26_Intel-000000?logo=apple&amp;logoColor=white" alt="macOS 14+ (Apple Silicon &amp; Intel)" />
  <a href="https://github.com/jqtmviyu/Seven/actions/workflows/ci.yml"><img src="https://github.com/jqtmviyu/Seven/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License" /></a>
</p>

<h3 align="center"><a href="https://github.com/jqtmviyu/Seven/releases/latest">Descargar última versión</a></h3>

<p align="center">Compilada con firma local · Código abierto (MIT)</p>

<p align="center">
  <a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.zh-TW.md">繁體中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <strong>Español</strong>
</p>

## Funciones principales

### Traduce y reescribe en cualquier app

- **Traducción de selección y entrada** — Resalta texto en cualquier app o abre el panel de entrada, alternando automáticamente entre tus dos idiomas preferidos.
- **Traducir y reemplazar** — Redacta en tu idioma dentro de un chat o campo editable y reemplázalo en el mismo sitio por la traducción.
- **Varios servicios, prompts de IA e historial** — Incluye Apple Translation, Youdao, Google y un diccionario offline inglés–chino descargable, además de OpenAI, Claude, Gemini, DeepSeek o endpoints compatibles con prompts personalizados, Markdown, lectura en voz alta y exportación a JSON/Markdown.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="Docs/assets/demo-selection-translate.gif" width="400" alt="Demostración de traducción de selección" /><br />
      <sub><b>Traducir selección</b> — resalta texto en cualquier app y tradúcelo al instante</sub>
    </td>
    <td align="center" width="50%">
      <img src="Docs/assets/demo-settings.gif" width="400" alt="Demostración de ajustes y personalización" /><br />
      <sub><b>Ajustes y temas</b> — personaliza atajos, servicios y apariencia</sub>
    </td>
  </tr>
</table>

### Temas y preferencias

- **Temas y preferencias** — Configura atajos globales, orden de servicios de traducción y seis idiomas de interfaz; elige temas distintos para modo claro y oscuro mientras Ajustes conserva el aspecto nativo de macOS con el color de acento del tema.

## Descarga

Seven funciona en **macOS 14.0 (Sonoma) o posterior** en Apple Silicon e Intel.

**Descarga directa:**

1. En **Assets**, descarga y descomprime el archivo `.zip`. [Última versión en GitHub](https://github.com/jqtmviyu/Seven/releases/latest)
2. Arrastra **Seven** a **Aplicaciones** y ábrela desde allí.

Estas compilaciones usan una firma local de desarrollo, sin firma Developer ID ni notarización de Apple, así que Gatekeeper bloquea el primer inicio. Haz clic derecho en **Seven** desde el Finder y elige **Abrir**, o ejecuta `xattr -dr com.apple.quarantine /Applications/Seven.app`. Descarga las nuevas versiones desde la página de [GitHub Releases](https://github.com/jqtmviyu/Seven/releases).

Concede permiso de **Accesibilidad** para la selección entre apps y Traducir y reemplazar.

## Privacidad

- **Cero telemetría** — Seven no recopila estadísticas de uso.
- **Credenciales en tu Mac** — Las claves API se guardan por instancia de servicio en un archivo local (permisos `0700` en directorio y `0600` en archivo) y se excluyen de exportaciones y registros.
- **Traducción en línea y detección local de idioma** — La traducción en línea envía el texto únicamente al proveedor elegido. Si la detección local de idioma no es concluyente, el detector en línea seleccionado (Youdao por defecto) puede recibir hasta 500 caracteres de la entrada; puedes cambiar a detección solo local en Ajustes. La síntesis de voz usa Youdao por defecto y solo solicita audio cuando inicias la reproducción.
- **Diagnósticos técnicos** — El panel de diagnóstico está oculto en las versiones oficiales. Los registros de desarrollo solo guardan eventos y métricas técnicas como tiempos y dimensiones, excluyendo textos del usuario, contenido del portapapeles, imágenes, títulos de ventanas y credenciales.

## Compilar desde el código fuente

<details>
<summary>Compilar, probar y empaquetar Seven</summary>

Usa **Xcode 26 o posterior** para compilar y empaquetar Seven. El paquete declara Swift tools 5.9, y la dependencia fijada de Markdown requiere **Swift 6.2 o posterior**, incluido en Xcode 26.

```sh
git clone https://github.com/jqtmviyu/Seven.git
cd Seven

swift build
swift test

# Ejecuta una vez si no tienes un certificado Developer ID Application
./setup-local-signing.sh

./build-app.sh release
open Seven.app
```

SwiftPM descarga las dependencias fijadas en la primera compilación. El script de empaquetado usa el nombre o huella SHA-1 del certificado en `SEVEN_SIGN_IDENTITY` si está definido; de lo contrario busca Developer ID Application en el llavero y recurre finalmente a la firma local de desarrollo. Usa `--local-signing` para omitir la detección automática de Developer ID, `--adhoc` para empaquetar sin certificado, o `--universal` para empaquetar para Apple Silicon e Intel. Para una compilación de desarrollo aislada, ejecuta `./build-app.sh release --variant dev`.

Consulta las [guías de ingeniería (chino simplificado)](AGENTS.md) y la [guía de publicación para mantenedores (chino simplificado)](Docs/Release.md).

</details>

## Agradecimientos

Seven utiliza [swift-markdown](https://github.com/swiftlang/swift-markdown) para el renderizado nativo de Markdown y [ECDICT](https://github.com/skywind3000/ECDICT) para el diccionario offline opcional inglés–chino.

Su flujo de trabajo también se inspira en grandes utilidades de macOS como Bob y Easydict.

Enlace de la comunidad: [LINUX DO](https://linux.do/).

## Licencia y comentarios

Seven es código abierto bajo la [Licencia MIT](LICENSE). Reporta errores o sugiere mejoras en [GitHub Issues](https://github.com/jqtmviyu/Seven/issues), comparte prompts de IA y preguntas en [Discussions](https://github.com/jqtmviyu/Seven/discussions), o consulta [SECURITY.md](SECURITY.md) para reportes privados de seguridad.
