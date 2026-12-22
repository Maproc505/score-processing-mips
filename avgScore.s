.data 

orig: .space 100	# In terms of bytes (25 elements * 4 bytes each)
sorted: .space 100

str0: .asciiz "Enter the number of assignments (between 1 and 25): "
str1: .asciiz "Enter score: "
str2: .asciiz "Original scores: "
str3: .asciiz "Sorted scores (in descending order): "
str4: .asciiz "Enter the number of (lowest) scores to drop: "
str5: .asciiz "Average (rounded down) with dropped scores removed: "
str6: .asciiz "All scores dropped!\n"

.text 

# This is the main program.
# It first asks user to enter the number of assignments.
# It then asks user to input the scores, one at a time.
# It then calls selSort to perform selection sort.
# It then calls printArray twice to print out contents of the original and sorted scores.
# It then asks user to enter the number of (lowest) scores to drop.
# It then calls calcSum on the sorted array with the adjusted length (to account for dropped scores).
# It then prints out average score with the specified number of (lowest) scores dropped from the calculation.
main: 
	addi $sp, $sp -4
	sw $ra, 0($sp)
	la $a0, str0 
	li $v0, 4 
	syscall 
	li $v0, 5	# Read the number of scores from user
	syscall
	
	# Your code here to handle invalid number of scores (can't be less than 1 or greater than 25)
	check_num:
		slti $t0, $v0, 1		# $t0 = 1 if number < 1
		bne  $t0, $zero, bad_num	# if so, it's bad
		slti $t0, $v0, 26		# $t0 = 1 if number < 26 (so number <= 25)
		beq  $t0, $zero, bad_num	# if not, it's > 25, so it's bad
		j    num_ok
	bad_num:
		la   $a0, str0			# print the prompt again
		li   $v0, 4
		syscall
		li   $v0, 5			# read a new number
		syscall
		j    check_num			# check the new number
	num_ok:
	
	move $s0, $v0	# $s0 = numScores
	move $t0, $0
	la $s1, orig	# $s1 = orig
	la $s2, sorted	# $s2 = sorted
loop_in:
	li $v0, 4 
	la $a0, str1 
	syscall 
	sll $t1, $t0, 2
	add $t1, $t1, $s1
	li $v0, 5	# Read elements from user
	syscall
	sw $v0, 0($t1)
	addi $t0, $t0, 1
	bne $t0, $s0, loop_in
	
	move $a0, $s0
	jal selSort	# Call selSort to perform selection sort in original array
	
	li $v0, 4 
	la $a0, str2 
	syscall
	move $a0, $s1	# More efficient than la $a0, orig
	move $a1, $s0
	jal printArray	# Print original scores
	li $v0, 4 
	la $a0, str3 
	syscall 
	move $a0, $s2	# More efficient than la $a0, sorted
	jal printArray	# Print sorted scores
	
	li $v0, 4 
	la $a0, str4 
	syscall 
	li $v0, 5	# Read the number of (lowest) scores to drop
	syscall
	
	# Your code here to handle invalid number of (lowest) scores to drop (can't be less than 0, or 
	# greater than the number of scores). Also, handle the case when number of (lowest) scores to drop 
	# equals the number of scores. 
	check_drop:
		slt  $t0, $v0, $zero		# $t0 = 1 if drop < 0
		bne  $t0, $zero, bad_drop	# if so, it's bad
		slt  $t0, $s0, $v0		# $t0 = 1 if numScores < drop (drop > numScores)
		bne  $t0, $zero, bad_drop	# if so, it's bad
		j    drop_ok
	bad_drop:
		la   $a0, str4			# print the drop prompt again
		li   $v0, 4
		syscall
		li   $v0, 5			# read a new number
		syscall
		j    check_drop			# check the new number
	drop_ok:
		move $s3, $v0			# $s3 = drop
		bne  $s3, $s0, do_calc		# if drop != numScores, keep going
		la   $a0, str6			# drop == numScores: print message
		li   $v0, 4
		syscall
		j    end			# skip the division by 0
	do_calc:
	
	move $a1, $v0
	sub $a1, $s0, $a1	# numScores - drop
	move $a0, $s2
	jal calcSum	# Call calcSum to RECURSIVELY compute the sum of scores that are not dropped
	
	# Your code here to compute average and print it (you may also end up having some code here to help 
	# handle the case when number of (lowest) scores to drop equals the number of scores
	sub  $t0, $s0, $s3		# $t0 = numScores - drop
	div  $v0, $t0			# sum / (numScores - drop)
	mflo $t1			# $t1 = quotient (rounded down)
	la   $a0, str5
	li   $v0, 4
	syscall
	move $a0, $t1
	li   $v0, 1			# print the average
	syscall
	li   $a0, 10			# newline
	li   $v0, 11
	syscall
	
end:	lw $ra, 0($sp)
	addi $sp, $sp 4
	li $v0, 10 
	syscall
	
	
# printList takes in an array and its size as arguments. 
# It prints all the elements in one line with a newline at the end.
printArray:
	move $t0, $a0          # $t0 = address of the array
	move $t1, $a1          # $t1 = length
	li   $t2, 0            # $t2 = i, starting at 0
	pa_loop:
		bge  $t2, $t1, pa_done # if i >= len, we're finished
		sll  $t3, $t2, 2       # $t3 = i * 4 (each int is 4 bytes)
		add  $t3, $t3, $t0     # $t3 = address of arr[i]
		lw   $a0, 0($t3)       # $a0 = arr[i]
		li   $v0, 1            # syscall 1 = print integer
		syscall
		li   $a0, 32           # 32 is the ASCII code for a space
		li   $v0, 11           # syscall 11 = print character
		syscall
		addi $t2, $t2, 1       # i = i + 1
		j    pa_loop           # go back to the top
	pa_done:
		li   $a0, 10           # 10 is the ASCII code for a newline
		li   $v0, 11
		syscall
		jr   $ra               # return to main

	
	
# selSort takes in the number of scores as argument. 
# It performs SELECTION sort in descending order and populates the sorted array
selSort:
	la   $t0, orig            # $t0 = address of orig
	la   $t1, sorted          # $t1 = address of sorted
	move $t2, $a0             # $t2 = len
	li   $t3, 0               # $t3 = i

	copy_loop:                # copy orig into sorted
		bge  $t3, $t2, copy_done
		sll  $t4, $t3, 2      # byte offset = i * 4
		add  $t5, $t4, $t0    # address of orig[i]
		lw   $t6, 0($t5)
		add  $t5, $t4, $t1    # address of sorted[i]
		sw   $t6, 0($t5)
		addi $t3, $t3, 1
		j    copy_loop
	copy_done:

	addi $t7, $t2, -1         # $t7 = len - 1
	li   $t3, 0               # i = 0

	outer:
		bge  $t3, $t7, sel_done   # stop when i >= len - 1
		move $t4, $t3             # maxIndex = i
		addi $t5, $t3, 1          # j = i + 1

		inner:
			bge  $t5, $t2, swap   # when j >= len, go swap
			sll  $t6, $t5, 2
			add  $t6, $t6, $t1
			lw   $t8, 0($t6)      # $t8 = sorted[j]
			sll  $t6, $t4, 2
			add  $t6, $t6, $t1
			lw   $t9, 0($t6)      # $t9 = sorted[maxIndex]
			ble  $t8, $t9, no_new_max
			move $t4, $t5         # sorted[j] is bigger, so maxIndex = j
		no_new_max:
			addi $t5, $t5, 1      # j++
			j    inner

		swap:
			sll  $t6, $t4, 2
			add  $t6, $t6, $t1    # address of sorted[maxIndex]
			lw   $t8, 0($t6)      # temp = sorted[maxIndex]
			sll  $t9, $t3, 2
			add  $t9, $t9, $t1    # address of sorted[i]
			lw   $t0, 0($t9)      # $t0 = sorted[i]
			sw   $t0, 0($t6)      # sorted[maxIndex] = sorted[i]
			sw   $t8, 0($t9)      # sorted[i] = temp
			addi $t3, $t3, 1      # i++
			j    outer
	sel_done:
		jr   $ra
	
	
# calcSum takes in an array and its size as arguments.
# It RECURSIVELY computes and returns the sum of elements in the array.
# Note: you MUST NOT use iterative approach in this function.
calcSum:
	addi $sp, $sp, -8         # make room for 2 words on the stack
	sw   $ra, 0($sp)          # save the return address
	sw   $a1, 4($sp)          # save len

	slt  $t0, $zero, $a1      # $t0 = 1 if 0 < len, else 0
	beq  $t0, $zero, cs_base  # if not (0 < len), then len <= 0: go return 0

	addi $a1, $a1, -1         # len - 1
	jal  calcSum              # $v0 = sum of arr[0..len-2]

	lw   $a1, 4($sp)          # get our own len back
	addi $t0, $a1, -1         # index of the last element = len - 1
	sll  $t0, $t0, 2          # times 4 for the byte offset
	add  $t0, $t0, $a0        # address of arr[len - 1]
	lw   $t0, 0($t0)          # $t0 = arr[len - 1]
	add  $v0, $v0, $t0        # sum = recursive result + arr[len - 1]
	j    cs_end

	cs_base:
		li   $v0, 0           # base case: empty array sums to 0

	cs_end:
		lw   $ra, 0($sp)      # restore return address
		addi $sp, $sp, 8      # free the stack space
		jr   $ra