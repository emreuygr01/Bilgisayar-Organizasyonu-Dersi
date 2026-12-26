# 32-Bit RISC-V (RV32I) Tek Çevrimli İşlemci

BIL303 Dönem Sonu Projesi

- **Ad Soyad:** Emre UYĞUR
- **Öğrenci No:** 222104037

## EDA Playground Bağlantısı

https://www.edaplayground.com/x/Xi4J

## Dosyalar

| Dosya | İçerik |
|---|---|
| `design.sv` | 7 alt modül ve üst modül (`riscv_single_cycle`) |
| `testbench.sv` | Saat, reset, dalga formu kaydı ve sonuç kontrolü |
| `program.mem` | 9 satırlık hex makine kodu |

## Desteklenen Komutlar

`add`, `sub`, `and`, `or`, `addi`, `lw`, `sw`, `beq`

## Beklenen Sonuçlar

| Hedef | Değer |
|---|---|
| x1 | 10 |
| x2 | 6 |
| x3 | 16 |
| x4 | 4 |
| RAM[4] | 16 |
| x5 | 16 |
| x6 | 0 (komut atlanır) |
| x7 | 20 |
