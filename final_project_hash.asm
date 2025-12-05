       .data 
prompt3:        .asciiz "Enter password: " 
ok_msg3:        .asciiz "\nAccess granted!\n" 
bad_msg3:       .asciiz "\nAccess denied.\n" 
full_msg3:      .asciiz "Full execution unlocked. Secret flag: FLAG{DEMO_HASH}\n" 
 
# Precomputed hash of "sunnyday" with hash = hash*31 + byte 
stored_hash:    .word   0x995BEF25 
 
input_buf3:     .space  32 
 
        .text 
        .globl main 
main: 
        # print prompt 
        la      $a0, prompt3 
        li      $v0, 4 
        syscall 
 
        # read string 
        la      $a0, input_buf3 
        li      $a1, 32 
        li      $v0, 8 
        syscall 
 
        # strip newline 
        la      $t0, input_buf3 
hash_strip_loop: 
        lb      $t1, 0($t0) 
        beq     $t1, $zero, hash_done_strip 
        li      $t2, 10 
        beq     $t1, $t2, hash_make_zero 
        addi    $t0, $t0, 1 
        j       hash_strip_loop 
 
hash_make_zero: 
        sb      $zero, 0($t0) 
 
hash_done_strip: 
        # compute hash of input_buf3 
        la      $t0, input_buf3      # ptr 
        li      $t4, 0               # hash = 0 
        li      $t5, 31              # multiplier 
 
hash_loop: 
        lb      $t1, 0($t0) 
        beq     $t1, $zero, hash_done    # stop at '\0' 
 
        # hash = hash * 31 + byte 
        mul     $t4, $t4, $t5       # t4 *= 31 (pseudo-instruction in MARS/SPIM) 
        addu    $t4, $t4, $t1       # t4 += byte 
        addi    $t0, $t0, 1 
        j       hash_loop 
 
hash_done: 
        # compare computed hash in t4 to stored_hash 
        lw      $t6, stored_hash 
        bne     $t4, $t6, hash_pw_fail 
 
hash_pw_ok: 
        la      $a0, ok_msg3 
        li      $v0, 4 
        syscall 
 
        la      $a0, full_msg3 
        li      $v0, 4 
        syscall 
 
        j       hash_exit 
 
hash_pw_fail: 
        la      $a0, bad_msg3 
        li      $v0, 4 
        syscall 
 
hash_exit: 
        li      $v0, 10 
        syscall 