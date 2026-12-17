## <Monitorización de Servicio>

Somos DevOps RC, S.A., una empresa dedicada a la monitorización de
sistemas informáticos, con sede en Coria del Río (Sevilla). En el servidor de
nuestra oficina tenemos instalados Prometheus y Grafana. Monitorizamos
sus parámetros básicos: CPU, memoria RAM, disco y red.

Actualmente también monitorizamos un servidor web situado en Hanói
(Vietnam). Nos han contratado en Londres (Reino Unido) para monitorizar
un servidor de bases de datos MariaDB y en Roma (Italia) para monitorizar
un firewall pfSense u OPNsense.

### Prerrequisitos

Antes de desplegar el entorno, las máquinas deben cumplir:

- **Sistema operativo:** Debian 12/13 o Ubuntu 22.04/24.04 con acceso `root` / `sudo`.
- **Red / Puertos:**
  - `22/TCP` (SSH) restringido a administración.
  - `<PUERTO>/TCP` (<Servicio>).
- **Paquetes requeridos:** `<paquete1>`, `<paquete2>`, `curl`, `git`.

### Esquema de infraestructura y servicios

**Leyenda:** 🟣 xxxxxxx · 🔵 xxxxxxx · 🟠 xxxxxxx · 🟢/🔴 xxxxxxx

```text
<Nombre de la Infraestructura / Proyecto>
└── 🟣 <Nodo o Capa Principal> (<IP / Red>)           <- Rol principal (ej. cortafuegos, router, proxy)
    ├── <Servicio de red 1>                             -> Descripción breve (ej. DHCP, DNS, VPN)
    ├── <Seguridad / Monitorización>                    -> Descripción breve (ej. IPS, Fail2ban, alertas)
    │
    ├── 🟣🟠 <Segmento / Servidor 1> (<VLAN / Subred>)
    │   ├── <Servicio principal> (<Puerto>)             -> Qué publica o gestiona
    │   └── 🟠 <Servicio aislado>                       -> Sin acceso público; solo tráfico autorizado
    │
    └── 🔵 <Segmento / Servidor interno> (<VLAN / Subred>)
        ├── 🟣🔵 <Servidor 2> (<IP>)                    -> Servicios internos implementados
        │   ├── <Servicio A>                            -> Función
        │   └── <Servicio B>                            -> Función
        └── 🟢 <Red / Cliente 1> (<Subred>)             -> Alcance y restricciones
```

### Índice de contenido

> *(Estos apartados son una base orientativa: puedes adaptar, añadir o **eliminar** los `.md` de `puntos/` que no necesites para tu proyecto).*

1. [Introducción y definición del proyecto](puntos/01_introduccion.md)
2. [Arquitectura, topología y requisitos](puntos/02_arquitectura_requisitos.md)
3. [Instalación y configuración](puntos/03_instalacion_configuracion.md)
4. [Seguridad, pruebas y verificación](puntos/04_seguridad_verificacion.md)
5. [Automatización y scripts](puntos/05_automatizacion_scripts.md)
6. [Copias de seguridad y recuperación](puntos/06_backup_recuperacion.md)
7. [Monitorización, alertas y logs](puntos/07_monitorizacion_logs.md)

### Uso rápido

```bash
# 1. Clonar el repositorio
git clone https://github.com/Kiko-flp/<nombre-repositorio>.git
cd <nombre-repositorio>

# 2. Preparar variables de entorno (si aplica)
cp .env.example .env

# 3. Desplegar servicios y verificar funcionamiento
sudo ./scripts/setup.sh
./scripts/verificar.sh
```

### Capturas de funcionamiento y verificación

*(Añadir en `img/` las capturas reales, esquemas o gráficas de los servicios funcionando y enlazarlas aquí).*

### Licencia

Este proyecto se distribuye bajo la licencia **GNU General Public License v3.0 (GPL-3.0)**. Consulta el archivo [LICENSE](LICENSE) para más detalles.

## Colaboradores del Proyecto:

Francisco López Pizarro

Oscar Lavado Vega

Daniel Silva Reina
