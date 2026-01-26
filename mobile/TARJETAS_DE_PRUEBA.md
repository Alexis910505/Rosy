# Tarjetas de Prueba para Testing

Estas son tarjetas de prueba que pasan la validación del algoritmo de Luhn y pueden usarse para probar el flujo completo de la aplicación.

## ⚠️ IMPORTANTE
Estas tarjetas son **SOLO PARA PRUEBAS** y no realizarán transacciones reales. Úsalas únicamente en el entorno de desarrollo.

---

## 💳 Tarjetas de Prueba

### Visa
```
Número: 4111111111111111
Nombre: Juan Pérez García
Expiración: 12/30
CVV: 123
```

```
Número: 4242424242424242
Nombre: María López Sánchez
Expiración: 06/30
CVV: 456
```

### Mastercard
```
Número: 5555555555554444
Nombre: Carlos Rodríguez Martínez
Expiración: 09/30
CVV: 789
```

```
Número: 5105105105105100
Nombre: Ana García Fernández
Expiración: 03/31
CVV: 321
```

### American Express
```
Número: 378282246310005
Nombre: Luis Hernández Torres
Expiración: 11/30
CVV: 1234
```

```
Número: 371449635398431
Nombre: Sofía Martínez Ruiz
Expiración: 05/31
CVV: 5678
```

### Discover
```
Número: 6011111111111117
Nombre: Diego Ramírez Vargas
Expiración: 08/30
CVV: 234
```

```
Número: 6011000990139424
Nombre: Laura Jiménez Castro
Expiración: 02/31
CVV: 567
```

---

## 📝 Notas

1. **Todas estas tarjetas pasan el algoritmo de Luhn** y serán validadas correctamente por el sistema.

2. **Fechas de expiración**: Usa fechas futuras (meses y años posteriores a la fecha actual).

3. **CVV**:
   - Visa, Mastercard, Discover: 3 dígitos (123, 456, etc.)
   - American Express: 4 dígitos (1234, 5678, etc.)

4. **Nombres**: Deben incluir nombre y apellido (ej: "Juan Pérez", "María López").

5. **No se realizarán cargos reales**: Estas tarjetas son solo para pruebas del flujo de validación y guardado.

---

## 🧪 Casos de Prueba Sugeridos

### Caso 1: Tarjeta Válida - Visa
- Número: `4111111111111111`
- Nombre: `Juan Pérez`
- Expiración: `12/25`
- CVV: `123`
- **Resultado esperado**: ✅ Validación exitosa, tarjeta guardada

### Caso 2: Tarjeta Inválida - Número Incorrecto
- Número: `4111111111111112` (último dígito incorrecto)
- **Resultado esperado**: ❌ Error: "El número de tarjeta no es válido"

### Caso 3: Tarjeta Vencida
- Número: `4242424242424242`
- Expiración: `01/20` (fecha pasada)
- **Resultado esperado**: ❌ Error: "La fecha de expiración no es válida o está vencida"

### Caso 4: CVV Incorrecto - American Express
- Número: `378282246310005`
- CVV: `123` (debe ser 4 dígitos)
- **Resultado esperado**: ❌ Error: "El CVV debe tener 4 dígitos para American Express"

### Caso 5: Nombre Incompleto
- Nombre: `Juan` (sin apellido)
- **Resultado esperado**: ❌ Error: "El nombre debe incluir nombre y apellido"

---

## 🔄 Flujo Completo de Prueba

1. **Agendar una cita**:
   - Selecciona servicios
   - Selecciona empleado
   - Selecciona fecha y horario
   - Ingresa datos de tarjeta (usa una de las tarjetas de prueba)
   - Acepta términos y condiciones
   - Confirma la cita

2. **Verificar que la tarjeta se guardó**:
   - Ve al Perfil
   - Toca "Métodos de Pago"
   - Deberías ver la tarjeta guardada con los últimos 4 dígitos

3. **Gestionar métodos de pago**:
   - Agregar otra tarjeta
   - Establecer una como predeterminada
   - Eliminar una tarjeta (si hay más de una)

---

## ✅ Validaciones que se Realizan

- ✅ Algoritmo de Luhn (número de tarjeta válido)
- ✅ Tipo de tarjeta detectado automáticamente
- ✅ Fecha de expiración no vencida
- ✅ CVV correcto según tipo de tarjeta (3 o 4 dígitos)
- ✅ Nombre completo (nombre y apellido)
- ✅ Guardado seguro (solo últimos 4 dígitos almacenados)

