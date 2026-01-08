[🇬🇧 English](README.en.md)
# Wstęp
Początek "Feel Good Inc." w E to przykład tworzenia melodii na stacji dyskietek w PC.
Celem programu jest zaprezentowanie sposobu na wykonanie "grającej stacji dyskietek" tylko za pomocą komputera.
Jest to możliwe dzięki odpowiedniej obsłudze kontrolera stacji dyskietek (FDC).
Przy pomocy ustawiania wartości w rejestrach SRT i DTR można zmieniać prędkość posuwu silnika krokowego głowicy.
Niestety, jest to sposób który pozwala wydobyć zawężoną pulę dźwięków ze względu na ograniczenia sprzętowe FDC.

Program jest bootowalny i został wykonany w x86 ASM na PC w trybie MBR.
# Sprzęt
W skład sprzętu potrzebnego do uruchomienia programu wchodzi:
- Komputer PC ze stacją dyskietek
- Dyskietka lub pendrive USB

Jeśli korzystasz z nośnika USB, upewnij się, że komputer obsługuje bootowanie z USB.
# Instalacja
Najpierw należy zassemblować plik FGE.ASM. W tym celu potrzeba `nasm`:
```
nasm FGE.ASM -o image.img
```
Następnie można wypalić plik wyjściowy dowolnym programem(Rufus, balenaEtcher itp.).
Jeżeli posiadasz Linuxa możesz wykonać nośnik rozruchowy znajdując najpierw odpowiedni dysk wg pojemności:
```
lsblk
```
Następnie, jeśli po podłączeniu dysk USB został automatycznie zamontowany, należy go wymontować(w miejsce sdX wstaw odpowiednią nazwę dysku):
```
sudo umount /dev/sdX?
```
Teraz wystarczy wgrać plik wyjściowy na dysk:
```
sudo dd if=image.img of=/dev/sdX bs=4M status=progress conv=fsync
```
Tak przygotowany nośnik powinien zbootować po podłączeniu do komputera.
# Szczegóły
Program jest ograniczony do absolutnego minimum. Miejsca w MBR jest niewiele i pozwala tylko na zamieszczenie krótkiego porgramu.
Jeśli chcesz stworzyć własną melodię, bądź użyć FDC w ten sposób, w [note_dividers.ods](note_dividers.ods) znajdziesz tabelę wartości rejestrów SRT i DTR dla danych tonów.
Baw się dobrze!
