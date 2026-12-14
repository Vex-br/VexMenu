// Search only. Never fold game identifiers, file paths or saved names.
#pragma once
#include <string>
#include <string_view>

namespace util {
inline std::string searchKey(std::string_view text) {
    std::string out;
    out.reserve(text.size());
    for (size_t i = 0; i < text.size(); ++i) {
        unsigned char c = text[i];
        if (c == 0xC3 && i + 1 < text.size()) {
            const unsigned char next = text[i + 1];
            if (next >= 0x80 && next <= 0xBF) {
                const unsigned char base = next | 0x20;
                char ascii = 0;
                if (base <= 0xA5) ascii = 'a';
                else if (base == 0xA7) ascii = 'c';
                else if (base <= 0xAB && base >= 0xA8) ascii = 'e';
                else if (base >= 0xAC && base <= 0xAF) ascii = 'i';
                else if (base >= 0xB2 && base <= 0xB6) ascii = 'o';
                else if (base >= 0xB9 && base <= 0xBC) ascii = 'u';
                if (ascii) { out += ascii; ++i; continue; }
            }
        }
        if (c == 0xCC && i + 1 < text.size() && !out.empty() && out.back() >= 'a' && out.back() <= 'z') {
            const unsigned char mark = text[i + 1];
            if (mark == 0x80 || mark == 0x81 || mark == 0x82 || mark == 0x83 || mark == 0x88 || mark == 0xA7) {
                ++i;
                continue;
            }
        }
        out += char(c >= 'A' && c <= 'Z' ? c + 32 : c);
    }
    return out;
}
}
