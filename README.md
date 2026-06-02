# FastBite — Sistema Experto de Inventario
## Proyecto III Corte | Programación Lógica en Prolog

---

## Descripción del Sistema

FastBite es un sistema experto compuesto que combina:
- Una **tienda web de comida rápida** (HTML/CSS/JS) deployada en Vercel
- Un **motor lógico en Prolog** que valida cada compra contra reglas de inventario

La lógica del archivo `.pl` se replica en el frontend para validación en tiempo real.

---

## Arquitectura del Conocimiento

Modelo usado: **Tripletas OAV (Objeto-Atributo-Valor)** + **Árbol de Decisión**

```
inventario(Producto, StockDisponible, LimiteCliente)
precio(Producto, Valor)
categoria(Producto, categoria, Tipo)
```

---

## Árbol de Decisión — validar_compra

```
¿Existe el producto?
  NO → rechazado: "producto no registrado"
  SI ↓
¿Hay stock > 0?
  NO → rechazado: "producto agotado"
  SI ↓
¿NuevaCantidad <= Stock?
  NO → rechazado: "supera stock físico"
  SI ↓
¿(CarritoActual + NuevaCantidad) <= LimiteCliente?
  NO → rechazado: "supera límite por cliente"
  SI ↓
¿(CarritoActual + NuevaCantidad) <= Stock?
  NO → rechazado: "stock insuficiente acumulado"
  SI → APROBADO ✓
```

---

## Estructura del Proyecto

```
proyecto-experto/
├── index.html                        ← Página web completa
├── sistema_experto_inventario.pl     ← Sistema experto en Prolog
├── vercel.json                       ← Config despliegue Vercel
└── README.md
```

---

## Requisitos Prolog Cumplidos

| Requisito del Profesor | Implementación |
|------------------------|---------------|
| Conjunciones (`,`) | Todas las reglas `validar_compra` usan AND |
| Disyunciones (`;`) | Presente en alternativas de rechazo |
| Operadores relacionales | `>=`, `=<`, `>`, `=\=`, `is` |
| No trivial (cruza variables) | Cruza Stock + LimiteCliente + CantidadCarrito + NuevaCantidad |
| OAV / Árbol de Decisión | inventario/3, categoria/3, precio/2 |

---

## Cómo Correr el Prolog (SWI-Prolog)

```bash
# 1. Abrir SWI-Prolog
swipl

# 2. Cargar el archivo
?- consult('sistema_experto_inventario.pl').

# 3. Consultas de demostración
```

### Consultas para la Defensa

```prolog
% CASO 1: Compra válida
?- validar_compra(hamburguesa_clasica, 0, 2, Estado, Motivo).
% Estado = aprobado
% Motivo = 'Compra valida: stock disponible y dentro del limite permitido'

% CASO 2: Rechazado — excede límite del cliente
?- validar_compra(alitas_bbq, 0, 5, Estado, Motivo).
% Estado = rechazado
% Motivo = 'Error: cantidad excede el limite maximo permitido por cliente'

% CASO 3: Rechazado — carrito acumulado supera límite
?- validar_compra(hamburguesa_doble, 2, 2, Estado, Motivo).
% Estado = rechazado
% Motivo = 'Error: ya tienes este producto en el carrito y la suma supera el limite'

% CASO 4: Alerta de stock
?- alerta_stock(alitas_bbq, Nivel).
% Nivel = bajo

% CASO 5: Todos los productos con stock crítico
?- alerta_stock(Producto, critico).

% CASO 6: Calcular total de compra
?- calcular_total(combo_familiar, 2, Total).
% Total = 56000

% CASO 7: Recomendar alternativa
?- recomendar_alternativa(alitas_bbq, Alternativa).

% CASO 8: Producto no existe
?- validar_compra(sushi, 0, 1, Estado, Motivo).
% Estado = rechazado
```

---

## Cómo Deployar en Vercel

1. Crear cuenta en [vercel.com](https://vercel.com)
2. Instalar Vercel CLI: `npm i -g vercel`
3. En la carpeta del proyecto: `vercel deploy`
4. O conectar el repositorio de GitHub en el dashboard de Vercel

---

## Integrantes

- Integrante 1: ________________
- Integrante 2: ________________
- Integrante 3: ________________

**Fecha de entrega:** Lunes 8 de Junio de 2026, 11:59 PM
**Defensa:** Martes 9 de Junio de 2026, 7:50 PM
