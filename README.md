# Ritmo

Un widget de vidrio para Mac para trabajar por bloques de tiempo. Armas tu día con bloques («Correos 25», «Diseño 1h30»), suena una alarma cuando termina cada uno y sigue solo con el siguiente. También ve tus reuniones de Google Calendar y te avisa antes de que empiecen.

<p align="center">
  <img src="docs/ritmo.png" width="400" alt="Ritmo con un bloque en curso y los que vienen">
  <br>
  <img src="docs/ritmo-mini.png" width="400" alt="Ritmo minimizado">
</p>

## Qué hace

- **Bloques con cuenta regresiva.** Al terminar uno suena una alarma y arranca el siguiente.
- **Ves a qué hora empieza cada bloque.** Si alguno choca con una reunión, aparece en naranjo.
- **Tus reuniones de hoy**, de una o varias cuentas de Google, con botón «Unirse» para Meet, Zoom o Teams y un aviso 5 minutos antes.
- **Siempre a la vista:** se queda encima de tus ventanas, y tocar sus botones no te saca de lo que estás haciendo.
- **Se minimiza a una barra chica** con el bloque actual y su tiempo.
- **Sonidos a elección** para el fin de bloque y para el aviso de reunión.
- **Si lo cierras, sigue donde iba.** Todo queda guardado en tu Mac.

## Instalar

Necesitas **macOS 15 (Sequoia) o más nuevo**. Funciona en Mac con chip Apple y con Intel.

**Opción 1: Terminal (la más fácil).** Abre la app Terminal, pega esto y aprieta Enter:

```sh
curl -fsSL https://raw.githubusercontent.com/FerchoL19/ritmo/main/install.sh | zsh
```

Descarga la última versión, la deja en tu carpeta Aplicaciones (`~/Applications`) y la abre.

**Opción 2: descargar.** Baja `Ritmo.zip` de la [última versión](https://github.com/FerchoL19/ritmo/releases/latest), descomprímelo y arrastra `Ritmo.app` a Aplicaciones. La app no está firmada por Apple, así que la primera vez macOS no la deja abrir. Para abrirla igual:

1. Ve a **Ajustes del Sistema › Privacidad y seguridad**.
2. Baja hasta el aviso de que Ritmo se bloqueó.
3. Toca **Abrir igualmente**.

**Opción 3: compilarla.** Con Xcode instalado:

```sh
git clone https://github.com/FerchoL19/ritmo.git
cd ritmo
./build.sh
```

## Conectar Google Calendar

Ritmo no se conecta a Google ni te pide la contraseña: lee el calendario que tu Mac ya sincroniza.

1. Agrega tus cuentas de Google en **Ajustes del Sistema › Cuentas de internet**, con Calendarios activado. Pueden ser varias.
2. En Ritmo, toca **Conectar Google Calendar** y acepta el permiso.
3. En el ícono de calendario eliges qué cuentas y qué calendarios mostrar.

Si agregas una reunión y no aparece, toca **↻**: le pide a macOS traer lo nuevo de Google al tiro.

## Cómo se usa

| Para… | Haz esto |
| --- | --- |
| Agregar un bloque | Escribe abajo el nombre y el tiempo, y Enter: `Correos 25`, `Diseño 1h30`, `Llamada 1:15`, `Almuerzo 45 min`. Sin tiempo quedan 25 min. |
| Agregar y empezar de inmediato | ⌘↩ en vez de Enter. |
| Pausar, sumar tiempo o saltar | Los botones del bloque actual: ⏯, «+5 min» y ⏭. |
| Eliminar un bloque | Desliza con dos dedos hacia la izquierda, clic derecho › Eliminar, o el basurero. |
| Reordenar | Arrastra el bloque hacia arriba o abajo. |
| Minimizar | El botón **–**. Con **⤢** vuelve a su tamaño. |
| Mover la ventana | Arrástrala desde el encabezado, donde dice «Ritmo». |
| Dejarla encima de todo | El pin: relleno = siempre encima; vacío = ventana normal. |
| Cambiar los sonidos | **⋯ › Sonidos**. |

## Privacidad

Todo queda en tu Mac. Los bloques se guardan en `~/Library/Application Support/Ritmo`, y el calendario se lee de tu Mac. Ritmo no tiene servidor, ni cuentas, ni analítica.

## Feedback

¿Algo no funciona o tienes una idea? [Abre un issue](https://github.com/FerchoL19/ritmo/issues/new/choose): hay un formulario para cada caso. Solo necesitas una cuenta de GitHub, que es gratis.

## Para desarrolladores

SwiftUI y AppKit, sin proyecto de Xcode. `./build.sh` compila con `swiftc`, corre las pruebas e instala en `~/Applications`. `./build.sh --release` arma el zip universal que se sube a cada versión.

- `Sources/App`: la ventana (un `NSPanel` flotante) y el arranque.
- `Sources/Services`: temporizador, calendario (EventKit), sonidos y guardado.
- `Sources/Views`: la interfaz.
- `scripts/`: generan el ícono y los sonidos propios.

## Licencia

[MIT](LICENSE)
