.data
prompt2:        .asciiz "Enter password: "
ok_msg2:        .asciiz "\nAccess granted!\n"
bad_msg2:       .asciiz "\nAccess denied.\n"
full_msg2:      .asciiz "Full execution unlocked. Secret flag: FLAG{DEMO_XOR}\n"

# "sunnyday" XOR 0x55, then a 0 terminator (not XORed)
# original: s u n n y d a y
# ASCII:    73 75 6E 6E 79 64 61 79
# XOR55:    26 20 3B 3B 2C 31 34 2C
encoded_secret:
    .byte 0x26, 0x20, 0x3B, 0x3B, 0x2C, 0x31, 0x34, 0x2C, 0x00

decoded_secret:
    .space 16            # enough space for "sunnyday\0"

input_buf2:
    .space 32

.text
.globl main

main:
    # print prompt
    la   $a0, prompt2
    li   $v0, 4
    syscall

    # read string
    la   $a0, input_buf2
    li   $a1, 32
    li   $v0, 8
    syscall

    # strip newline from input
    la   $t0, input_buf2

xor_strip_loop:
    lb   $t1, 0($t0)
    beq  $t1, $zero, xor_done_strip
    li   $t2, 10
    beq  $t1, $t2, xor_make_zero
    addi $t0, $t0, 1
    j    xor_strip_loop

xor_make_zero:
    sb   $zero, 0($t0)

xor_done_strip:
    # decode encoded_secret into decoded_secret using XOR 0x55
    la   $t0, encoded_secret   # src
    la   $t1, decoded_secret   # dst

decode_loop:
    lb   $t2, 0($t0)           # t2 = encoded byte
    beq  $t2, $zero, decode_done
    li   $t3, 0x55
    xor  $t2, $t2, $t3         # decode: byte ^ 0x55
    sb   $t2, 0($t1)
    addi $t0, $t0, 1
    addi $t1, $t1, 1
    j    decode_loop

decode_done:
    sb   $zero, 0($t1)         # null-terminate decoded_secret

    # now compare input_buf2 with decoded_secret
    la   $t0, input_buf2
    la   $t1, decoded_secret

xor_cmp_loop:
    lb   $t2, 0($t0)
    lb   $t3, 0($t1)
    bne  $t2, $t3, xor_pw_fail
    beq  $t2, $zero, xor_pw_ok   # both '\0' and equal
    addi $t0, $t0, 1
    addi $t1, $t1, 1
    j    xor_cmp_loop

xor_pw_ok:
    la   $a0, ok_msg2
    li   $v0, 4
    syscall

    la   $a0, full_msg2
    li   $v0, 4
    syscall

    j    xor_exit

xor_pw_fail:
    la   $a0, bad_msg2
    li   $v0, 4
    syscall

xor_exit:
    li   $v0, 10
    syscall
