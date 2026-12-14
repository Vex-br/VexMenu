#include "../../src/search.h"
#include <cassert>
int main() {
    using util::searchKey;
    assert(searchKey(u8"VEÍCULO") == "veiculo");
    assert(searchKey(u8"Animações") == "animacoes");
    assert(searchKey(u8"AÇÃO") == "acao");
    assert(searchKey(u8"Ac\u0327a\u0303o") == "acao");
    assert(searchKey(u8"Saúde") == "saude");
    assert(searchKey(u8"Ônibus") == "onibus");
    assert(searchKey(u8"João / São Paulo") == "joao / sao paulo");
    assert(searchKey(u8"日本語") == u8"日本語");
    assert(searchKey(u8"Preço: R$ 1.234,56") == "preco: r$ 1.234,56");
    assert(searchKey("0xAB12") == "0xab12");
    assert(searchKey("").empty());
    assert(searchKey("\xc3") == "\xc3");
    assert(searchKey(u8"Elevação off-road extrema").find(searchKey("elevacao")) == 0);
}
