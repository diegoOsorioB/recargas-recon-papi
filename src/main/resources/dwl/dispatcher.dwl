%dw 2.0

import * from dw::Runtime
import obtenerGenerador, obtenerGeneradorFooter from dwl::registroGeneradores

fun dispatcher(payload) =
    do {
        var proveedor = upper(payload.proveedor as String)
        var parametros = {
            transacciones: payload.transacciones default [],
            fechaConciliada: payload.fechaConciliada,
            horaGeneracion: payload.horaGeneracion default "",
            estatusIncluidos: payload.estatusIncluidos default []
        }
        var generador = obtenerGenerador(proveedor)
        ---
        if (generador == null)
            fail("Proveedor no soportado: " ++ proveedor)
        else
            generador(parametros)
    }

fun dispatcherFooter(payload) =
    do {
        var proveedor = upper(payload.proveedor as String)
        var generador = obtenerGeneradorFooter(proveedor)
        ---
        if (generador == null)
            fail("No existe generador de footer para: " ++ proveedor)
        else
            generador({
                cantidad: payload.cantidad default 0,
                importe: payload.importe default 0
            })
    }