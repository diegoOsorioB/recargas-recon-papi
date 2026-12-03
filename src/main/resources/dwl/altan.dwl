%dw 2.0
import * from dwl::common

fun generarArchivoAltan(payload: Object): Object =
    do {
        var transacciones = payload.transacciones default []
        var fechaConciliada = payload.fechaConciliada
        var horaGeneracion = payload.horaGeneracion

        var nombreArchivo =
            "ALTAN_CONC_" ++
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
            "H,ALTAN," ++
            (fechaConciliada replace "-" with "") ++
            "," ++ horaGeneracion

        var detalle = validas map (t) ->
            "D," ++
            escapar(t.idTransaccion) ++ "," ++
            escapar(t.msisdn) ++ "," ++
            monto2(t.monto as Number) ++ "," ++
            fmtYyyyMMdd(t.fechaHora as DateTime) ++ "," ++
            fmtHHmmss(t.fechaHora as DateTime) ++ "," ++
            escapar(t.autorizacion) ++ "," ++
            escapar(t.sku)

        var suma =
            sum(validas map (t) -> t.monto as Number) default 0

        var footer =
            "T," ++
            (sizeOf(validas) as String) ++ "," ++
            monto2(suma)

        ---
        {
            nombreArchivo: nombreArchivo,
            contenido: joinBy([header] ++ detalle ++ [footer], "\n"),
            escritos: sizeOf(validas),
            rechazados: sizeOf(rechazadas),
            importeTotal: suma,
            registrosRechazados: rechazadas map (t) ->
                t ++ {
                    motivo: "MSISDN_INVALIDO"
                }
        }
    }