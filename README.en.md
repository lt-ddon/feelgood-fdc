# Overview
The beginning of "Feel Good Inc." on the FDD is an example of creating a melody on a PC floppy drive.
The program's purpose is to demonstrate how to make a "playing floppy drive" using only a computer.
This is possible by proper handling of the floppy disk controller (FDC).
By setting values in the SRT and DTR registers you can change the head stepping motor speed.
Unfortunately, this method produces a limited range of sounds due to the hardware limitations of the FDC.

The program is bootable and was written in x86 ASM for PC in MBR mode.
# Hardware
The hardware required to run the program includes:
- A PC with a floppy drive
- A floppy disk or a USB flash drive

If you use a USB flash, make sure the computer supports booting from USB.
# Installation
First assemble the file FGE.ASM. You will need `nasm`:
```
nasm FGE.ASM -o image.img
```
Then you can write the output file to USB flash using any program (Rufus, balenaEtcher, etc.).
If you are using Linux you can create a bootable device by first finding the appropriate disk by capacity:
```
lsblk
```
Next, if the USB disk was automatically mounted after plugging in, unmount it (replace sdX with the correct disk name):
```
sudo umount /dev/sdX?
```
Now write the output file to the disk:
```
sudo dd if=image.img of=/dev/sdX bs=4M status=progress conv=fsync
```
The prepared media should boot when connected to the computer.
# Details
The program is reduced to the absolute minimum. There is very little space in the MBR and it only allows placing a small program.
If you want to create your own melody or use the FDC in this way, in [note_dividers.ods](note_dividers.ods) you'll find a table of SRT and DTR register values for the given notes.
Have fun!
