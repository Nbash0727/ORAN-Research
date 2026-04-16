onbreak {quit -f}
onerror {quit -f}

vsim  -lib xil_defaultlib Microblaze_Echo_Server_opt

set NumericStdNoWarnings 1
set StdArithNoWarnings 1

do {wave.do}

view wave
view structure
view signals

do {Microblaze_Echo_Server.udo}

run 1000ns

quit -force
