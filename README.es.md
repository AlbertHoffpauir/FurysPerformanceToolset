# Fury's Performance Toolset

**Retirado.** Este addon ahora forma parte de [Fury's Quality of Life](https://github.com/AlbertHoffpauir/Fury-s-Quality-of-Life): su comprobador de addons hace lo mismo. Este repositorio queda como historial y no recibirá más actualizaciones.

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | **Español** | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Aviso de IA:** el código de este addon se escribió con ayuda de IA, a partir de mis diseños e indicaciones. Pruebo cada versión en el juego con mis propios personajes antes de publicarla, y la mantengo.

**Descubre dentro del juego qué lo hace ir lento.**

Graba un minuto de juego, o tu próximo inicio de sesión, y una ventana muestra cuánto tiempo usó cada addon, qué funciones fueron las más lentas y qué tan fluido fue cada segundo. Todo se cuenta en el juego. No se guarda nada en bruto, así que el archivo guardado sigue siendo pequeño y no hay recarga para exportar ni programa fuera del juego.

## Lo que necesitas

Necesitas estas bibliotecas gratuitas. En Minion, busca cada una e instálala.

- [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (versión 43 o más reciente). Crea la página de ajustes.
- [LibFury](https://www.esoui.com/downloads/info5161-LibFury.html) (2026.12.22.02 o más reciente). Contiene el aspecto, las ventanas emergentes y las ventanas de ajustes que comparten todos los addons de Fury.
- [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 o más reciente), de votan, Sharlikran y Dack. LibFury la necesita.

El addon está hecho para teclado y ratón. No está hecho ni probado para el modo mando.

## Cómo usarlo

1. Escribe `/fperf` en el chat y pulsa Intro. Se abre la ventana.
2. Haz clic en **Grabar** y juega como siempre durante un minuto: abre las ventanas que usas, combate, fabrica. Mientras graba, el juego va más lento. Es la grabadora del propio juego, no este addon.
3. Cuando se detiene, cuenta un poco en cada fotograma y luego muestra el resultado.

Para el lag justo después de iniciar sesión, haz clic en **Grabar una recarga**. Pregunta primero y recarga la interfaz. Un cronómetro mide cuánto tarda en cargar cada addon, y la grabación empieza en cuanto vuelves al mundo y dura un minuto. O activa **Ajustes de Performance Toolset > Grabar mi próximo inicio de sesión**: hace lo mismo una vez en tu próximo inicio de sesión o recarga y luego se desactiva solo. La grabadora queda apagada durante la carga misma: con muchos addons la ralentiza tanto que el servidor puede desconectarte.

## La ventana

- **Addons**: el tiempo propio de cada addon, su tiempo con las llamadas al juego que hizo, su segundo más ocupado y su parte de todo el trabajo. Haz clic en un addon para ver sus funciones más lentas.
- **Funciones**: las 200 funciones más lentas de la grabación, con archivo y línea. Las funciones del juego aparecen bajo el addon que las llamó.
- **Segundos**: fotogramas por segundo, fotograma más largo, trabajo de Lua, el addon y la función más ocupados de cada segundo. El gráfico de arriba muestra lo mismo; pasa el ratón por una barra para ver los addons más ocupados. Una grabación de inicio de sesión marca el segundo en que llegaste.
- **Carga** (solo Grabar una recarga): cuánto tardó en cargar cada addon, medido con un cronómetro, y el resto de la carga que usó el juego hasta que estuviste en el mundo.
- **Comparar con** pone una grabación más antigua junto a esta, para que veas qué hizo un cambio.
- **Exportar** copia cualquier lista como texto, con tabulaciones entre las columnas.

Se guardan tus últimas 10 grabaciones.

## Comandos

- `/fperf` abre la ventana
- `/fperf record [segundos]` graba ahora (60 segundos sin número, hasta 300)
- `/fperf stop` detiene una grabación antes de tiempo
- `/fperf reload` recarga, cronometra la carga de cada addon y luego graba el primer minuto después
- `/fperf start` abre «Empieza aquí»
- `/fperf settings` abre los ajustes

También hay teclas para la ventana y para Grabar / detener en Controles.

## Bueno saber

- Los tiempos son de toda la grabación, y el juego va más lento mientras graba. Compara los addons entre sí, no con tus fotogramas por segundo habituales.
- Los addons que cargan antes que este (sobre todo bibliotecas) no están en la lista Carga.

## Idiomas

Inglés, alemán, francés, español, ruso, japonés y chino simplificado. Las traducciones son automáticas. Se agradece una mejor redacción.

## Agradecimientos

La idea de mirar el rendimiento de los addons dentro del juego le debe mucho a ESO Profiler de sirinsidiator y votan. Este addon no usa nada de su código. Lee el perfilador de scripts del propio juego a su manera.

## Licencia

[PolyForm Noncommercial 1.0.0](LICENSE).

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
