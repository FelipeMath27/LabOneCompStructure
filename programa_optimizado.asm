# Laboratorio: Estructura de Computadores
# Actividad: Optimización de Pipeline en Procesadores MIPS
# Objetivo: Calcular Y[i] = A * X[i] + B eliminando paradas (stalls) de Load-Use.
# Archivo: programa_optimizado.asm

.data
    vector_x: .word 1, 2, 3, 4, 5, 6, 7, 8
    vector_y: .space 32                     
    const_a:  .word 3                        
    const_b:  .word 5                        
    size:   .word 8                        
.text
.globl main
main:
    # --- Inicialización ---
    la $s0, vector_x      # Cargar la dirección base del vector X en $s0
    la $s1, vector_y      # Cargar la dirección base del vector Y en $s1
    lw $t0, const_a       # Cargar el valor de la constante A en $t0
    lw $t1, const_b       # Cargar el valor de la constante B en $t1
    lw $t2, size        # Cargar el tamaño del vector (8) en $t2
    li $t3, 0             # Inicializar el índice i = 0 en el registro $t3
loop:
    # --- Condición de salida ---
    beq $t3, $t2, fin     # Si i ($t3) es igual al tamaño ($t2), saltar a 'fin'
    
    # --- Cálculo de direcciones (Anticipado para optimización) ---
    sll $t4, $t3, 2       # Desplazamiento: $t4 = i * 4 (ajuste por tamaño de palabra)
    addu $t5, $s0, $t4    # $t5 = dirección de X[i] (Base X + desplazamiento)
    addu $t9, $s1, $t4    # $t9 = dirección de Y[i] (Base Y + desplazamiento). Movido aquí para optimizar.
    
    # --- Carga de dato y Optimización de Stall ---
    lw $t6, 0($t5)        # Iniciar la carga del dato X[i] desde la memoria a $t6
    
    # OPTIMIZACIÓN: Rellenamos el ciclo de espera (Load-Use Delay Slot)
    # Mientras el procesador espera que el dato llegue de memoria, incrementamos el índice.
    addi $t3, $t3, 1      # i = i + 1. Esta instrucción elimina el stall del siguiente 'mul'.
    
    # --- Operación aritmética ---
    # Al haber una instrucción entre 'lw' y 'mul', el riesgo Load-Use desaparece.
    mul $t7, $t6, $t0     # $t7 = X[i] * A (El valor de $t6 ya está disponible)
    addu $t8, $t7, $t1    # $t8 = $t7 + B ($t8 = A * X[i] + B)
    
    # --- Almacenamiento de resultado ---
    sw $t8, 0($t9)        # Guardar el resultado en el vector Y[i]
    
    # --- Salto del bucle ---
    j loop                # Saltar al inicio del bucle para la siguiente iteración
fin:
    # --- Finalización del programa ---
    li $v0, 10            # Código de servicio 10 para terminar la ejecución
    syscall               # Llamada al sistema para cerrar el programa