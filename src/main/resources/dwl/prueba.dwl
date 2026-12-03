%dw 2.0
import common from dwl::common

output application/json
---
{
    prueba: common::monto2(100),
    estatus: common::filtrarEstatus(
        [
            {estatus: "EXITOSA"},
            {estatus: "FALLIDA"}
        ],
        "EXITOSA"
    )
}