# Econova

[![CI](https://github.com/yasmramos/econova/actions/workflows/ci.yml/badge.svg)](https://github.com/yasmramos/econova/actions/workflows/ci.yml)
[![Release](https://github.com/yasmramos/econova/actions/workflows/release.yml/badge.svg)](https://github.com/yasmramos/econova/actions/workflows/release.yml)

**Sistema contable de partida doble escrito en [Oskel](https://github.com/yasmramos/Oskel).**

Econova lleva el plan de cuentas, el diario, el mayor, los terceros, las
facturas de venta y compra con IVA, los cobros y pagos, el cierre de ejercicio
y los informes clásicos. Los importes son decimales exactos de dos posiciones:
nunca se usa un `double` para el dinero.

```text
ECONOVA · SISTEMA CONTABLE

Estudio Nova S.A.  ·  30-71234567-8
Resumen ejecutivo
Período: completo

Cuentas: 29    Terceros: 3    Asientos: 13    Facturas: 4

Tesorería y capital de trabajo
Caja: 56.050,00    Banco: 122.648,00    Disponible: 178.698,00
Cuentas por cobrar: 12.100,00    Cuentas por pagar: 0,00
IVA crédito fiscal: 3.402,00    IVA débito fiscal: 8.400,00    IVA a pagar: 4.998,00

Resultado
Ingresos: 40.000,00    Gastos: 12.700,00    Resultado: 27.300,00

Posición patrimonial
Activo: 235.700,00    Pasivo: 8.400,00    Cuadra: sí
```

## Características

- **Partida doble real**: cada asiento se valida contra el plan de cuentas,
  debe cuadrar, usa cuentas imputables y no puede caer en un ejercicio cerrado.
- **Plan de cuentas jerárquico por código**, con cuentas agrupadoras (no
  imputables), cuentas de movimiento y cuentas de naturaleza contraria
  (por ejemplo, la depreciación acumulada, un activo de naturaleza acreedora).
- **Terceros**: clientes y proveedores con cuenta de control y mayor auxiliar.
  Cada línea de asiento puede llevar `tercero` y `documento`.
- **Facturación con IVA**: facturas de venta y de compra con varias líneas,
  cantidad decimal, precio, alícuota por línea, subtotal, IVA y total. La
  factura genera su asiento automáticamente.
- **Cobros y pagos**: totales o parciales, con estado `pendiente`/`pagada`,
  asiento de tesorería y saldo pendiente recalculado.
- **Anulación con contra-asiento**: no se borra nada; se registra el reverso y
  el original queda marcado como anulado.
- **Cierre de ejercicio**: lleva ingresos y gastos a cero y transfiere el
  resultado a resultados acumulados (`3100`). Después del cierre el ejercicio
  no admite más asientos.
- **Informes**: balance de comprobación (sumas y saldos), estado de resultados,
  situación patrimonial, libro diario, libro mayor, resumen de IVA con detalle
  de facturas, mayor auxiliar de terceros, cuenta corriente, comprobante de
  asiento y listado/detalle de facturas.
- **Persistencia JSON** con importes como texto decimal y **CSV** para el
  diario (exportar e importar).
- **CLI en español**, códigos de salida estables y formato monetario
  `1.234,56`.
- **Pruebas** de dinero, cuentas, asientos, libro, facturas, informes,
  persistencia, demo y CLI.

## Requisitos

Econova se ejecuta con el intérprete de Oskel. Para compilarlo desde el código
fuente:

```sh
git clone https://github.com/yasmramos/Oskel.git
cd Oskel
./build.sh
```

Eso deja el ejecutable en `Oskel/build/oskel`. También puede usar una
instalación de Oskel que ya tenga `oskel` en el `PATH`.

## Ejecución rápida

Desde este repositorio:

```sh
export OSKEL=/ruta/a/Oskel/build/oskel
export OSKEL_STDLIB=/ruta/a/Oskel/std
export OSKEL_MODULE_ROOT="$PWD/src"

# Un libro de ejemplo completo, sin tocar el disco:
"$OSKEL" src/main.oskl demo
```

Si `oskel` está instalado con su biblioteca estándar, basta con:

```sh
OSKEL_MODULE_ROOT=src oskel src/main.oskl demo
```

Con `oskelp` (el gestor de proyectos de Oskel):

```sh
oskelp run -- demo
oskelp test
```

El archivo `oskel.toml` declara el paquete y el punto de entrada
`src/main.oskl`.

### Compilación nativa

Econova también se puede compilar a un binario nativo en modo *hosted* (usa la
biblioteca estándar del sistema para archivos y argumentos):

```sh
make native OSKEL=/ruta/a/Oskel/build/oskel
./econova demo
./econova iniciar --empresa "Mi PyME SRL"
```

El binario resultante se llama `econova` y queda ignorado por git. La salida de
la VM y la del binario nativo puede compararse con `diff`; en `demo` son
idénticas.

### Atajos

```sh
make demo          # libro de ejemplo
make test          # las nueve suites
make check         # comprobación de compilación
make fmt           # oskel-fmt sobre src/ y tests/
make lint          # oskelint con la regla truthy-condition
```

## Primeros pasos

```sh
# Crea data/econova.json con el plan de cuentas por defecto.
"$OSKEL" src/main.oskl iniciar \
  --empresa "Mi PyME SRL" --id-fiscal "30-12345678-9"

# Un cliente y un proveedor.
"$OSKEL" src/main.oskl tercero agregar CLI001 "Andes SRL" cliente "30-70111222-3"
"$OSKEL" src/main.oskl tercero agregar PROV001 "Insumos del Sur" proveedor "30-70999888-1"

# Una factura de venta: número, tercero, fecha y líneas
# descripción|cuenta|cantidad|precio|iva.
"$OSKEL" src/main.oskl factura venta 0001-2026 CLI001 2026-01-05 \
  "Consultoría|4100|1|25000|21"

# Cobro total al banco.
"$OSKEL" src/main.oskl factura cobrar V-0001-2026 1010 2026-01-10

# Un asiento manual: cuenta:debe:haber[:tercero[:documento]].
"$OSKEL" src/main.oskl asiento 2026-01-31 "Sueldos de enero" \
  5100:8000: 2200::8000

# Informes del ejercicio.
"$OSKEL" src/main.oskl balance --ejercicio 2026
"$OSKEL" src/main.oskl resultados --ejercicio 2026
"$OSKEL" src/main.oskl situacion --ejercicio 2026
"$OSKEL" src/main.oskl iva --ejercicio 2026
```

El libro se guarda por defecto en `data/econova.json`. Use `--datos <ruta>`
para trabajar con otro archivo.

## Comandos

| Comando | Qué hace |
| --- | --- |
| `demo` | Imprime un libro de ejemplo completo (no usa el disco). |
| `iniciar` | Crea el libro con el plan de cuentas por defecto. |
| `resumen` | Indicadores principales. Es el comando por defecto. |
| `plan` | Lista el plan de cuentas. |
| `cuenta listar` | Lista las cuentas. |
| `cuenta agregar <código> <nombre> <tipo>` | Agrega una cuenta (`activo`, `pasivo`, `patrimonio`, `ingreso`, `gasto`). |
| `cuenta ver <código>` | Libro mayor de una cuenta. |
| `tercero listar` | Lista clientes y proveedores con su saldo. |
| `tercero agregar <id> <nombre> <tipo> [identificación] [cuenta]` | Agrega un tercero. |
| `tercero ver <id>` | Cuenta corriente de un tercero. |
| `asiento <fecha> 'descripción' <línea> ...` | Registra un asiento manual. |
| `asiento ver <id>` | Comprobante de un asiento. |
| `asiento anular <id> [fecha]` | Anula con un contra-asiento. |
| `factura venta <número> <tercero> <fecha> <línea> ...` | Factura de venta. |
| `factura compra <número> <tercero> <fecha> <línea> ...` | Factura de compra. |
| `factura listar [venta\|compra]` | Lista facturas. |
| `factura ver <id>` | Detalle de una factura. |
| `factura cobrar <id> <cuenta> [fecha] [importe]` | Cobra una factura de venta. |
| `factura pagar <id> <cuenta> [fecha] [importe]` | Paga una factura de compra. |
| `factura anular <id> [fecha]` | Anula una factura sin pagos. |
| `diario` | Libro diario. |
| `mayor <cuenta>` | Libro mayor de una cuenta. |
| `balance` | Balance de comprobación (sumas y saldos). |
| `resultados` | Estado de resultados. |
| `situacion` | Situación patrimonial. |
| `iva` | Resumen y detalle de IVA. |
| `terceros` | Mayor auxiliar de terceros. |
| `cuenta-corriente <id>` | Movimientos de un tercero. |
| `comprobante <id>` | Detalle de un asiento. |
| `cerrar <año> [fecha]` | Cierra el ejercicio. |
| `exportar <archivo.csv>` | Exporta el diario a CSV. |
| `importar <archivo.csv>` | Importa asientos desde CSV. |
| `version` | Muestra la versión. |
| `ayuda` | Muestra la ayuda. |

### Opciones globales

| Opción | Descripción |
| --- | --- |
| `-d, --datos <ruta>` | Libro JSON (por defecto `data/econova.json`). |
| `--desde <AAAA-MM-DD>` | Fecha inicial del informe. |
| `--hasta <AAAA-MM-DD>` | Fecha final del informe. |
| `--ejercicio <año>` | Atajo: `01-01` a `12-31` del año. |
| `--color` | Colorea los títulos de los informes. |
| `-v, --verbose` | Muestra el libro cargado. |
| `--empresa <nombre>` | Nombre de la empresa para `iniciar`. |
| `--id-fiscal <texto>` | Identificación fiscal para `iniciar`. |
| `--moneda <símbolo>` | Símbolo de moneda (por defecto `$`). |
| `--forzar` | Sobrescribe el libro existente en `iniciar`. |
| `--ref <texto>` | Referencia de un asiento manual. |
| `--vencimiento <fecha>` | Vencimiento de una factura (por defecto, 30 días). |
| `--agrupadora` | Crea una cuenta agrupadora (no imputable). |
| `--notas <texto>` | Observaciones de una factura. |

### Formatos de entrada

**Línea de asiento**: `cuenta:debe:haber[:tercero[:documento]]`. Un solo lado
es positivo; el otro se deja vacío:

```text
1010:25000:           # 25.000 al debe de Banco
3000::25000           # 25.000 al haber de Capital social
1100:1210::CLI001:V-1 # con tercero y documento
```

**Línea de factura**: `descripción|cuenta|cantidad|precio[|iva]`. La alícuota
por defecto es `21`. El separador `|` evita los problemas de espacios y comas
en la descripción:

```text
Consultoría|4100|1|25000|21
Mercaderías|1300|12|350.50|21
Servicio exento|4100|1|1000|0
```

**Importes**: se aceptan coma o punto decimal y separadores de miles:
`1.234,56`, `1234.56`, `1234,56`, `$ 1.234,56`.

## Criterios contables

- **Escala**: los importes se guardan con dos decimales; las cantidades de
  factura con tres. El redondeo es *mitad hacia arriba* (`HALF_UP`) y se aplica
  por línea de factura.
- **Naturaleza**: activo y gasto son deudoras; pasivo, patrimonio e ingreso son
  acreedoras. Una cuenta puede declarar la naturaleza contraria (contra-cuenta),
  como `1590 Depreciación acumulada`.
- **IVA**: una venta debita cuentas por cobrar por el total y acredita el
  ingreso por el neto y `2100 IVA débito fiscal` por el impuesto. Una compra
  debita el gasto o inventario por el neto y `1200 IVA crédito fiscal` por el
  impuesto, y acredita cuentas por pagar por el total.
- **Cierre**: el asiento de cierre debita cada ingreso con saldo acreedor,
  acredita cada gasto con saldo deudor y lleva la diferencia a
  `3100 Resultados acumulados`. La fecha de cierre es el 31-12 salvo que se
  indique otra; no puede haber asientos posteriores a esa fecha. El ejercicio
  queda cerrado y no admite más asientos. Los ejercicios cerrados muestran sus
  cuentas de resultado en cero y el resultado dentro del patrimonio.
- **Anulación**: un asiento o una factura se anula con un contra-asiento; el
  original y el reverso quedan en el diario y se compensan en los saldos.

## Estructura del proyecto

```text
econova/
├── AGENTS.md                   instrucciones para agentes y colaboradores
├── oskel.toml                  manifiesto del paquete
├── data/                       libro JSON por defecto (no versionado)
├── .github/workflows/          CI y publicación de releases
├── docs/adr/                   decisiones de arquitectura
├── src/
│   ├── main.oskl               punto de entrada
│   └── econova/
│       ├── money.oskl          decimales exactos y formato monetario
│       ├── accounts.oskl       tipos, naturalezas y plan de cuentas
│       ├── parties.oskl        clientes y proveedores
│       ├── journal.oskl        construcción, validación e ids
│       ├── ledger.oskl         saldos, balance, resultados, patrimonio, cierre
│       ├── invoices.oskl       ventas, compras, IVA, cobros y pagos
│       ├── reports.oskl        informes de texto
│       ├── persistence.oskl    JSON y CSV
│       ├── demo.oskl           libro de ejemplo
│       └── cli.oskl            interfaz de línea de comandos
└── tests/                      nueve suites de pruebas
```

## Desarrollo

El código, los nombres internos, los comentarios y las pruebas están en inglés;
la interfaz de usuario sigue en español. La política completa y los comandos de
desarrollo están en [`AGENTS.md`](AGENTS.md), y la decisión se documenta en
[`docs/adr/0001-english-code-spanish-ui.md`](docs/adr/0001-english-code-spanish-ui.md).

## Pruebas

La vía canónica es `oskelp test`:

```sh
OSKEL_MODULE_ROOT="$PWD/src" oskelp test
```

`oskelp` debe estar en el `PATH` junto con `oskelc`. Si usa un toolchain local,
exporte `OSKEL_STDLIB` o añada el prefijo de Oskel al `PATH`. La CI usa Oskel
v0.7.0 desde su release oficial.

Cada `tests/*_test.oskl` es un programa completo: si termina con código 0, la
suite pasó. También puede ejecutar una suite sola:

```sh
OSKEL_MODULE_ROOT=src OSKEL_STDLIB=/ruta/a/Oskel/std \
  /ruta/a/Oskel/build/oskel tests/ledger_test.oskl
```

## CI/CD

- **CI** (`.github/workflows/ci.yml`): en cada push a `main` y en cada pull
  request ejecuta formato, compilación, lint, `oskelp test`, build nativo y
  comparación byte a byte del `demo` entre la VM y el binario.
- **Release** (`.github/workflows/release.yml`): al publicar un tag `v*`
  repite las pruebas, compila el binario Linux x86-64, genera un tar.gz con
  checksum y crea la release de GitHub.

Para publicar una versión:

```sh
git tag v1.0.0
git push origin v1.0.0
```

## Persistencia y respaldo

El libro completo vive en un único JSON legible:

```json
{
  "version": 1,
  "company": {"name": "Mi PyME SRL", "taxId": "30-12345678-9", "currency": "$"},
  "accounts": [{"code": "1000", "name": "Caja", "type": "asset", "side": "debit", "postable": true}],
  "entries": [{"id": "A-...", "date": "2026-01-05", "type": "sale", "lines": [{"account": "1100", "debit": "30250.00", "credit": "0.00"}]}]
}
```

Las claves y los valores internos del JSON están en inglés (`asset`, `debit`,
`sale`, `paid`). La interfaz sigue mostrando las etiquetas en español
(`Activo`, `deudora`, `venta`, `pagada`).

Los importes se guardan como texto (`"30250.00"`) para que una carga no cambie
un centavo. Para respaldar, copie el archivo JSON. Para intercambiar el diario
con otra herramienta, use `exportar`/`importar` CSV.

## Alcance y próximos pasos

Econova es un sistema contable general y didáctico, no un ERP. No incluye
multi-moneda, conciliación bancaria automática, liquidación de sueldos,
depreciación automática, presupuestos, inventario permanente, permisos de
usuario, base de datos ni interfaz gráfica. La arquitectura está separada por
módulos para agregarlos sin tocar el núcleo:

- `money.oskl` y `journal.oskl` no saben nada de facturas ni de la CLI.
- `ledger.oskl` sólo conoce cuentas, terceros y asientos.
- `invoices.oskl` compone asientos y no imprime nada.
- `reports.oskl` sólo lee el libro.
- `cli.oskl` es la única capa que toca archivos y la salida estándar.

## Licencia

Apache License 2.0. Consulte [LICENSE](LICENSE).
