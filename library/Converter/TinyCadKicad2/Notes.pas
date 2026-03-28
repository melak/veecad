TinyCAD to Kicad2 Library Converter
-----------------------------------

// command line params
eg. TinyCad_Kicad.exe c:\myfolder\*.TCLib c:\myfolder\Kicad2

// the first command line param defines one of more files.

    // : a single file c:\myfolder\mylib.TCLib
    // : multiple files using a wildcard c:\myfolder\*.TCLib 
    
// the second command line param defines an output directory
    // c:\myfolder\Kicad

After startup, the Memo shows all the input files that have been located. If
no files are located, the Memo shows, "No files found at <path\name>".

The "Display TinyCad Library" and "Display Kicad2 Conversion" buttons operate 
only on the first file listed in the memo. 

"Display TinyCad Library" reads the TcLIb SQLite file and displays the data for 
all the symbols contained in it.

The "Display Kicad2 Converson" button shows the corresponding Kicad2 text 
generated from the TinyCAD library. This button allows convenient debug.  

The Convert Batch button causes all TinyCAD library files to be processed, each
one producing a corresponding Kicad .kicad_sym file in the output directory.


************ KICAD FORMAT **************


