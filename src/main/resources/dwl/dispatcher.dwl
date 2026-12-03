%dw 2.0
import * from dw::Runtime
import * from dwl::altan
import * from dwl::diri
import * from dwl::virgin
import * from dwl::att
import * from dwl::mtcenter

fun dispatcher(payload) = do {
    var proveedor = upper(payload.proveedor as String)

    var parametros = {
        transacciones: payload.transacciones,
        fechaConciliada: payload.fechaConciliada,
        horaGeneracion: payload.horaGeneracion,
        estatusIncluidos: payload.estatusIncluidos
    }
    ---
    if (proveedor == "ALTAN")
        generarArchivoAltan(parametros)
    else if (proveedor == "DIRI")
        generarArchivoDiri(parametros)
    else if (proveedor == "VIRGIN")
        generarArchivoVirgin(parametros)
    else if (proveedor == "ATT")
        generarArchivoATT(parametros)
    else if (proveedor == "MTCENTER")
        generarArchivoMTCenter(parametros)
    else
        fail("Proveedor no soportado: " ++ proveedor)
}