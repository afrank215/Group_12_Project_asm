.data
prompt:     .asciiz "Enter password: "
ok_msg:     .asciiz "\nAccess granted!\n"
bad_msg:    .asciiz "\nAccess denied.\n"
full_msg:   .asciiz "Full execution unlocked. Secret flag: FLAG{DEMO_PLAIN}\n"

# Plaintext secret – VERY easy to see in Ghidra/ImHex
secret:     .asciiz "sunnyday"

input_buf:  .space 32        # user input buffer

.text
.globl main

main:
    # print prompt
    la   $a0, prompt
    li   $v0, 4
    syscall

    # read string into input_buf (max 31 chars + null)
    la   $a0, input_buf
    li   $a1, 32
    li   $v0, 8
    syscall

    # strip newline from input
    la   $t0, input_buf       # t0 = ptr into input_buf

strip_nl_loop:
    lb   $t1, 0($t0)          # t1 = *t0
    beq  $t1, $zero, done_strip   # if '\0' end
    li   $t2, 10              # '\n'
    beq  $t1, $t2, make_zero
    addi $t0, $t0, 1
    j    strip_nl_loop

make_zero:
    sb   $zero, 0($t0)        # replace '\n' with '\0'

done_strip:
    # Compare input_buf with secret (strcmp-style)
    la   $t0, input_buf       # t0 = ptr to input
    la   $t1, secret          # t1 = ptr to secret

cmp_loop:
    lb   $t2, 0($t0)          # t2 = input[i]
    lb   $t3, 0($t1)          # t3 = secret[i]
    bne  $t2, $t3, pw_fail    # mismatch → fail
    beq  $t2, $zero, pw_ok    # if both are '\0', and equal, success
    addi $t0, $t0, 1
    addi $t1, $t1, 1
    j    cmp_loop

pw_ok:
    # correct password
    la   $a0, ok_msg
    li   $v0, 4
    syscall

    la   $a0, full_msg
    li   $v0, 4
    syscall

    j    exit_prog

pw_fail:
    la   $a0, bad_msg
    li   $v0, 4
    syscall

exit_prog:
    li   $v0, 10
    syscall
