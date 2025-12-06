.data
# Prompt is split into pieces to avoid a single obvious string
p1: .asciiz "Enter "
p2: .asciiz "password"
p3: .asciiz ": "
ok_msg_obf: .asciiz "\nAccess granted!\n"
bad_msg_obf: .asciiz "\nAccess denied.\n"
full_msg_obf: .asciiz "Full execution unlocked. Secret flag: FLAG{DEMO_OBFUSCATED}\n"
# Stored hash of "sunnyday" (hash = hash * 31 + byte), but obfuscated:
# real_hash = 0x995BEF25
# part1 XOR part2 = real_hash
hash_part1: .word 0xAAAA0000
hash_part2: .word 0x33F1EF25
# A bogus hash to confuse a reverse engineer (never actually reachable)
bogus_hash: .word 0xDEADBEEF
input_obf: .space 32
.text
.globl main
# main is kind of a dispatcher with extra noise
main:
# "dispatcher" that does nothing useful but looks complex
li $t7, 1
li $t8, 2
add $t9, $t7, $t8 # t9 = 3
beq $t9, $zero, fake_path # never taken
nop
j real_entry
fake_path:
# dead code (won't run)
li $v0, 10
syscall
########################################################
# Real entry point
########################################################
real_entry:
# Print the full prompt in three pieces
la $a0, p1
li $v0, 4
syscall
la $a0, p2
li $v0, 4
syscall
la $a0, p3
li $v0, 4
syscall
# Read user input
la $a0, input_obf
li $a1, 32
li $v0, 8
syscall
# Call a useless function to waste time / confuse
jal waste_time
nop
# Strip newline from input
la $t0, input_obf
strip_loop_obf:
lb $t1, 0($t0)
beq $t1, $zero, strip_done_obf
li $t2, 10
beq $t1, $t2, strip_make_zero_obf
addi $t0, $t0, 1
j strip_loop_obf
strip_make_zero_obf:
sb $zero, 0($t0)
strip_done_obf:
# Compute hash(input_obf) with hash = hash * 31 + byte
la $t0, input_obf
li $t4, 0 # hash accumulator
li $t5, 31 # multiplier
hash_loop_obf:
lb $t1, 0($t0)
beq $t1, $zero, hash_done_obf
mul $t4, $t4, $t5 # t4 *= 31
addu $t4, $t4, $t1 # t4 += byte
addi $t0, $t0, 1
j hash_loop_obf
hash_done_obf:
# Reconstruct the real stored hash from two parts
lw $t6, hash_part1
lw $t7, hash_part2
xor $t6, $t6, $t7 # t6 = real_hash
# Also load a bogus hash just to add confusion
lw $t8, bogus_hash
# Final check is made deliberately indirect:
# We'll set a "flag" register based on the comparison.
li $t9, 0 # flag = 0
bne $t4, $t6, not_equal_obf
nop
# If equal, set flag = 1
li $t9, 1
j after_compare_obf
not_equal_obf:
# useless comparison against bogus_hash, never used
beq $t4, $t8, after_compare_obf
nop
after_compare_obf:
# if flag == 1 => success; else fail
beq $t9, $zero, pw_fail_obf
nop
pw_ok_obf:
la $a0, ok_msg_obf
li $v0, 4
syscall
la $a0, full_msg_obf
li $v0, 4
syscall
j exit_obf
pw_fail_obf:
la $a0, bad_msg_obf
li $v0, 4
syscall
exit_obf:
li $v0, 10
syscall
########################################################
# Useless subroutine to confuse control flow
########################################################
waste_time:
# Simple dummy loop
li $t0, 5
waste_loop:
addi $t0, $t0, -1
bgtz $t0, waste_loop
nop
jr $ra
nop