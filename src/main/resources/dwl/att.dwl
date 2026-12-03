%dw 2.0
import * from dwl::common

fun generarArchivoATT(payload: Object): Object =
    do {
        var transacciones = payload.transacciones default []
        var fechaConciliada = payload.fechaConciliada

        var nombreArchivo =
            "ATT_MX_RECON_" ++
            (fechaConciliada replace "-" with "") ++
            ".csv"

        var incluidos = filtrarEstatus(
            transacciones,
            payload.estatusIncluidos
        )

        var validas = incluidos filter (t) ->
            msisdnValido(t.msisdn)

        var rechazadas = incluidos filter (t) ->
            not msisdnValido(t.msisdn)

        var header =
            "HDR,ATT," ++
            (fechaConciliada replace "-" with "")

        var detalle = validas map (t) ->
            "52" ++
            t.msisdn ++ "," ++
            monto2(t.monto as Number) ++ "," ++
            fmtIsoUtc(t.fechaHora as DateTime) ++ "," ++
            (t.autorizacion default "") ++ "," ++
            t.idTransaccion ++ "," ++
            (t.puntoVenta default "")

        var suma =
            sum(validas map (t) -> t.monto as Number) default 0

        var footer =
            "TRL," ++
            (sizeOf(validas) as String) ++ "," ++
            monto2(suma)

        ---
        {
            nombreArchivo: nombreArchivo,
            contenido: joinBy([header] ++ detalle ++ [footer], "\r\n"),
            escritos: sizeOf(validas),
            rechazados: sizeOf(rechazadas),
            importeTotal: suma,
            registrosRechazados: rechazadas map (t) ->
                t ++ { motivo: "MSISDN_INVALIDO" }
        }
    }