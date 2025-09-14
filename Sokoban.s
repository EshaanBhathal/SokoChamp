.data
gridsize:   				.byte 8,8
character:  				.byte 0,0
box:        				.byte 0,0
target:     				.byte 0,0
winner:     				.byte 0,0
tournamentBoard:            .byte 0,0,0,0,0,0
movesOfBest:				.word 0
numMovesBest:				.word 0
seed: 						.word 40
bestPlayer:					.byte 0
introPrompt:				.string "\nWelcome To Sokoban!!\n\n"
exitPrompt:					.string "\nThank you for Playing!!\n\n"
dividerPrompt:				.string "\n---------------------------------------\n"
prompt:       				.string "Enter Input:\nq - Menu, r - Restart, wasd - Controls \n"
errorPrompt1: 				.string "No Changes Made!\n"
errorPrompt2: 				.string "\nImproper input, try again.\n"
winnerPrompt: 				.string "You have won!!\n"
beginPrompt:  				.string "Select the Mode:\n0 - Normal\n1 - Multiplayer\n2 - Exit \n"
playerAmountPrompt:  		.string "How many players are playing: (1 or more) \n"
multiplayerWinnerPrompt1:   .string "\nLeaderboard:\n"
multiplayerWinnerPrompt2:	.string ". Player "
multiplayerWinnerPrompt3:	.string " , Moves - "
multiplayerTurnPrompt1:		.string "Player "
multiplayerTurnPrompt2:		.string ", your turn!!\n\n"
replayPrompt:				.string "\n\nWould you like to see the replay of the best player? (y - yes n - no)\n"
replayPrompt1:				.string "\nThe replay of player "
replayPrompt2:				.string ": \n\n"
newline: 					.string "\n"


.text
.globl _start

_start:
	# get dimensions
	la t0, gridsize
	lb t2, 0(t0) # column
	lb t1, 1(t0) # row
	
	# go to loop
	menuLoop:
	
		la t0, movesOfBest
		sw x0, 0(t0)
		la t0, numMovesBest
		sw x0, 0(t0)
		la t0, bestPlayer
		sb x0, 0(t0)
		
		mv t5, a0
		# print divider
		la t3, dividerPrompt
		mv a0, t3
		li a7, 4
		ecall
		mv a0, t5

		# print intro
		la t3, introPrompt
		mv a0, t3
		li a7, 4
		ecall
		
		badInput:
		
		# print the menu prompt
		la t3, beginPrompt
		mv a0, t3
		li a7, 4
		ecall

		# check user input and choose mode
		li a7, 12
		ecall
		
		mv t5, a0
		# print divider
		la t3, dividerPrompt
		mv a0, t3
		li a7, 4
		ecall
		mv a0, t5

		li t4, 48
		beq a0, t4, game
		li t4, 49
		beq a0, t4, multiplayer
		li t4, 50
		beq a0, t4, exit
		
		mv t5, a0
		# print divider
		la t3, errorPrompt2
		mv a0, t3
		li a7, 4
		ecall
		mv a0, t5

		# loop again if invalid input
		j badInput
	
generation:

	generateCharacter:
		
		# get the column
		la t3, character
		mv a0, t2
		addi a0, a0, -2
		mv t5, ra
		jal rand
		mv ra, t5
		sb a0, 0(t3)
		# for tournament
		la t0, tournamentBoard
		sb a0, 0(t0)
		
		mv a2, a0
		
		# get the row
		addi t3, t3, 1
		mv a0, t1
		addi a0, a0, -2
		mv t5, ra
		jal rand
		mv ra, t5
		sb a0, 0(t3)
		# for tournament
		la t0, tournamentBoard
		sb a0, 1(t0)
		mv a3, a0
		
		j generateTarget

	validateTarget:
		
		# check if overlap
		bne a5, a3, generateBox
		bne a4, a2, generateBox

	generateTarget:
	
		# get the column
		la t3, target
		mv a0, t2
		addi a0, a0, -2
		mv t5, ra
		jal rand
		mv ra, t5
		sb a0, 0(t3)
		# for tournament
		la t0, tournamentBoard
		sb a0, 2(t0)
		mv a4, a0
		
		# get the row
		addi t3, t3, 1
		mv a0, t1
		addi a0, a0, -2
		mv t5, ra
		jal rand
		mv ra, t5
		sb a0, 0(t3)
		# for tournament
		la t0, tournamentBoard
		sb a0, 3(t0)
		mv a5, a0
		
		j validateTarget
		
	validateBox:
		
		# Check if overlap
    	beq t6, a3, checkColumnCharacter # row of box == row of character
    	j checkTarget

		checkColumnCharacter:
    		bne a6, a2, checkTarget # column of box = column of character
			j generation

		checkTarget:
    		bne t6, a5, boxValidation # row of box == row of target

		checkColumnTarget:
    		bne a6, a4, boxValidation # column of box == column of target
			j generation
		
		# Check if target and box are valid
		boxValidation:
		li t3, 1

		beq t6, t3, checkTopRow     	# check for top corners
		addi t4, t1, -2
		beq t6, t4, checkBottomRow  	# check for bottom corners
		j checkColumn         		    # If neither row, it's not a corner

		checkTopRow:
			beq a6, t3, invalidPosition   	# top left corner
			addi t4, t2, -2 
			beq a6, t4, invalidPosition		# top right corner
			bne t6, a5, invalidPosition     # check if box is playable with given target
			j checkColumn

		checkBottomRow:
			beq a6, t3, invalidPosition  	# bottom left corner
			addi t4, t2, -2
			beq a6, t4, invalidPosition     # bottom right corner
			bne t6, a5, invalidPosition     # check if box is playable with given target
			j checkColumn

		invalidPosition:
			j generation
		
		# Check column case
		checkColumn:
			beq a6, t3, checkSide         # If box is beside left wall, check if playable
			addi t4, t2, -2
			beq a6, t4, checkSide         # If box is beside right wall, check if playable
			j good
			# Check if the box is playable
			checkSide:
				bne a6, a4, generation
			good:
				j doneValidation
		
	generateBox:
	
		# get the column
		la t3, box
		mv a0, t2
		addi a0, a0, -2
		mv t5, ra
		jal rand
		mv ra, t5
		sb a0, 0(t3)
		# for tournament
		la t0, tournamentBoard
		sb a0, 4(t0)
		mv a6, a0
		
		# get the row
		addi t3, t3, 1
		mv a0, t1
		addi a0, a0, -2
		mv t5, ra
		jal rand
		mv ra, t5
		sb a0, 0(t3)
		# for tournament
		la t0, tournamentBoard
		sb a0, 5(t0)
		mv t6, a0

		j validateBox

	doneValidation:
		
		jr ra

# adds the boundary to the stack
createBoard:
	mv t3, sp # position of old sp
	# allocate space in sp for board
	mul t0, t1, t2
	slli t0, t0, 2
	sub sp, sp, t0
	# store the board bounds
	mv a3, sp 		# position of old sp
	li t4, 0x23 	# boundary symbol
	li a4, 0x20 	# inner space symbol
	addi t5, t2, -2 # number of empty space
	addi t0, t1, -2 # number of inner rows
	li t6, 0 		# position of column
	li a1, 0 		# position of row
	
	# add the upper bound
	upperBound:
		beq t6, t2, sideBound
		sw t4, 0(sp)
		addi sp, sp, 4
		addi t6, t6, 1
		j upperBound
	# add the side bounds
	sideBound:
		addi a1, a1, 1
		bgt a1, t0, lowerBound
		sw t4, 0(sp)
		li a3, 0
		addi sp, sp, 4
		# add spaces for playable area
		innerLoop:
			sw a4, 0(sp)
			addi sp, sp, 4
			addi a3, a3, 1
			bne a3, t5, innerLoop
		sw t4, 0(sp)
		addi sp, sp, 4
		j sideBound
	# add the lower bounds
	lowerBound:
		li t6, 0
		inner:
			beq t6, t2, end
			sw t4, 0(sp)
			addi sp, sp, 4
			addi t6, t6, 1
			j inner
	end:
		mv sp, t3
		jr ra

# adds the character, box, and target to the stack
addObjects:
	# move stack pointer to top left of board
	mv t6, sp
	mul t0, t1, t2
	slli t0, t0, 2
	sub sp, sp, t0
	
	# Add the target
	la t3, target
	lb t4, 0(t3) # Column
	lb t3, 1(t3) # Row
	
	# calculate location and place in stack
	mul t3, t3, t2
	add t4, t4, t3
	slli t4, t4, 2
	add t4, t4, sp
	li t3, 88
	sb t3, 0(t4)
	
	# Add the character
	la t3, character
	lb t4, 0(t3) # Column
	lb t3, 1(t3) # Row
	
	# calculate location and place in stack
	mul t3, t3, t2
	add t4, t4, t3
	slli t4, t4, 2
	add t4, t4, sp
	li t3, 42
	sb t3, 0(t4)
	
	# Add the box
	la t3, box
	lb t4, 0(t3) # Column
	lb t3, 1(t3) # Row
	
	# calculate location and place in stack
	mul t3, t3, t2
	add t4, t4, t3
	slli t4, t4, 2
	add t4, t4, sp
	li t3, 79
	sb t3, 0(t4)
	
	mv sp, t6
	jr ra

# prints the board from stack in terminal
printBoard:
	# place stack pointer in top left of board
	mv t5, sp
	mul t0, t1, t2
	slli t0, t0, 2
	sub sp, sp, t0
	
	# iterate through the board
	li t3, 0 # row
	iterateRow:
		beq t3, t1, end3
		li t4, 0 # colum
		iterateColumn:
			beq t4, t2, end2
			
			# print the board piece
			lb a0, 0(sp)
    		li a7, 11
    		ecall
			addi t4, t4, 1
			addi sp, sp, 4
			j iterateColumn
		end2:
		li a0, 10
    	li a7, 11
    	ecall
		addi t3, t3, 1
		j iterateRow
	end3:
	mv sp, t5
	jr ra

# runs a single game
game:
	li s5, 0
	jal generation
	li s10, 0 # keeps track of moves
	# loops until game is done
	gameLoop:
		# print board
		jal createBoard
		jal addObjects
		jal printBoard
		
		# ask user for input
		li a7, 4
    	la a0, prompt
    	ecall
		
		# recieve input
		li a7, 12
    	ecall
		mv s5, a0
		
		# print newline
		li a0, 10
    	li a7, 11
    	ecall
	
		# check if user wants to end
		li s6, 113 # character to menu
		beq s6, s5, menuLoop
		li s6, 114 # character to restart
		beq s6, s5, game
		
		# check if user inputs A or D
		li s6, 97 # character to move left
		beq s6, s5, leftMovement
		li s6, 100 # character to move right
		beq s6, s5, rightMovement
		li s6, 119 # character to move up
		beq s6, s5, upMovement
		li s6, 115 # character to move down
		beq s6, s5, downMovement
		
		# throw error message and ask again
		improperInput:
		
			li a7, 4
    		la a0, errorPrompt2
    		ecall
			j gameLoop
		
		leftMovement:
		
			# check movement dont exceed border		
			la s7, character
			lb s8, 0(s7)
			addi s8, s8, -1
			li s9, 1
			blt s8, s9, noChange
				
			mv a1, s8
			lb a2, 1(s7)
			la s9, box
			lb a3, 0(s9)
			lb a4, 1(s9)
			jal equalCoordinate
			li t6, 1
			# jump if box not moved
			beq a0, t6, noPushBox1
			
			# check if pushing box does not exceed border
			addi a3, a3, -1
			blt a3, t6, noChange
			sb a3, 0(s9)
			
			noPushBox1:
			sb s8, 0(s7)
			j checkWinner
		
		rightMovement:
		
			# check movement dont exceed border	
			la s7, character
			lb s8, 0(s7)
			addi s8, s8, 1
			addi t5, t2, -2
			bgt s8, t5, noChange
			
			mv a1, s8
			lb a2, 1(s7)
			la s9, box
			lb a3, 0(s9)
			lb a4, 1(s9)
			jal equalCoordinate
			li t6, 1
			# jump if box not moved
			beq a0, t6, noPushBox2
			
			# check if pushing box does not exceed border
			addi a3, a3, 1
			bgt a3, t5, noChange
			sb a3, 0(s9)
			
			noPushBox2:
			sb s8, 0(s7)
			j checkWinner
			
		downMovement:
		
			# check movement dont exceed border	
			la s7, character
			lb s8, 1(s7)
			addi s8, s8, 1
			addi t5, t1, -2
			bgt s8, t5, noChange
			
			lb a1, 0(s7)
			mv a2, s8
			la s9, box
			lb a3, 0(s9)
			lb a4, 1(s9)
			jal equalCoordinate
			li t6, 1
			# jump if box not moved
			beq a0, t6, noPushBox3
			
			# check if pushing box does not exceed border
			addi a4, a4, 1
			bgt a4, t5, noChange
			sb a4, 1(s9)
			
			noPushBox3:
			sb s8, 1(s7)
			j checkWinner
			
		upMovement:
		
			# check movement dont exceed border	
			la s7, character
			lb s8, 1(s7)
			addi s8, s8, -1
			li t5, 1
			blt s8, t5, noChange
			
			lb a1, 0(s7)
			mv a2, s8
			la s9, box
			lb a3, 0(s9)
			lb a4, 1(s9)
			jal equalCoordinate
			li t6, 1
			# jump if box not moved
			beq a0, t6, noPushBox4
			
			# check if pushing box does not exceed border
			addi a4, a4, -1
			blt a4, t5, noChange
			sb a4, 1(s9)
			
			noPushBox4:
			sb s8, 1(s7)
			j checkWinner
			
		checkWinner:
			addi s10, s10, 1 # increment number of moves
			
			li t5, 1
			beq s11, t5, multi2 # if game is run through multiplayer
			j notMulti
			
			multi2:
				# store the location of each object
				# allocate space
				mv t3, sp
				sub sp, sp, s0
				addi sp, sp, -1
				li t5, 12
				mul t4, s10, t5
				sub sp, sp, t4
				# storing locations
				la t5, character
				lb t4, 0(t5)
				sb t4, 0(sp)
				lb t4, 1(t5)
				sb t4, 2(sp)
				la t5, box
				lb t4, 0(t5)
				sb t4, 4(sp)
				lb t4, 1(t5)
				sb t4, 6(sp)
				la t5, target
				lb t4, 0(t5)
				sb t4, 8(sp)
				lb t4, 1(t5)
				sb t4, 10(sp)
				
				mv sp, t3
			notMulti:
			
			# check if box location == target location
			la s7, box
			lb a1, 0(s7)
			lb a2, 1(s7)
			la s9, target
			lb a3, 0(s9)
			lb a4, 1(s9)
			# returns 0 if equal, 1 if not
			jal equalCoordinate
			li t6, 1
			beq a0, t6, notWinner
	
			# Print winner prompt
			li a7, 4
			la a0, winnerPrompt
			ecall
			
			li t5, 1
			beq s11, t5, multi # if game is run through multiplayer
			j notWinner
			
			# if multiplayer return
			multi:
				# show final board
				jal createBoard
				jal addObjects
				jal printBoard
				la t5, numMovesBest
				lw t5, 0(t5)
				# jump if the best players number of moves
				# is 0 or greater than current player
				blt s10, t5, movesOfBestCond
				li t0, 0
				beq t5, t0, movesOfBestCond
				j notBest

				# storing replay of the best
				movesOfBestCond:
					li a7, 9
					li t6, 12
					mul t5, s10, t6
					mv a0, t5
					ecall
					la t4, movesOfBest
					sw a0, 0(t4)
					la t4, numMovesBest
					sw s10, 0(t4)
					
					# replay stored in sp
					mv t3, sp
					sub sp, sp, s0
					addi sp, sp, -1
					addi sp, sp, -12
					
					li t4, 1
					la t5, movesOfBest
					lw t5, 0(t5)
					
					innerloop2:
					
						# loops until all moves stored
						bgt t4, s10, endLoop2
						# stors location of all items
						lb t6, 0(sp)
						sb t6, 0(t5)
						lb t6, 2(sp)
						sb t6, 1(t5)
						lb t6, 4(sp)
						sb t6, 2(t5)
						lb t6, 6(sp)
						sb t6, 3(t5)
						lb t6, 8(sp)
						sb t6, 4(t5)
						lb t6, 10(sp)
						sb t6, 5(t5)
						# moves stack pointer
						addi sp, sp, -12
						addi t4, t4, 1
						addi t5, t5, 6

						j innerloop2

					endLoop2:
					mv sp, t3
				# not best so game done
				notBest:
				j doneGame
			
			notWinner:
				j gameLoop
				
		noChange:
			# if box is pushed to invalid location, error prompt sent
			li a7, 4
    		la a0, errorPrompt1
    		ecall
			j gameLoop

		j gameLoop
	endGame:

# prints a replay of the best player
replay:
	
	# print some user-friendly prompts
	la a0, replayPrompt1
	li a7, 4
	ecall
	
	# load best player
	la a0, bestPlayer
	lb a0, 0(a0)
	li a7, 1
	ecall
	
	la a0, replayPrompt2
	li a7, 4
	ecall
	
	# get original board
	la t0, tournamentBoard
	la t5, character
	lb t6, 0(t0)
	sb t6, 0(t5)
	lb t6, 1(t0)
	sb t6, 1(t5)
	la t5, target
	lb t6, 2(t0)
	sb t6, 0(t5)
	lb t6, 3(t0)
	sb t6, 1(t5)
	la t5, box
	lb t6, 4(t0)
	sb t6, 0(t5)
	lb t6, 5(t0)
	sb t6, 1(t5)
	
	# print starting board
	jal createBoard
	jal addObjects
	jal printBoard
	
	# load the moves
	li s4, 1
	la s10, numMovesBest
	lw s10, 0(s10)
	
	replayLoop:
		# loop until all moves are printed
		bgt s4, s10, endreplayLoop
		
		# delaying the replay
		li s11, 3000000
        delay:
        	addi s11, s11, -1
        	bne s11, x0, delay
		
		# move to the location storing current move
		la t0, movesOfBest
		lw t0, 0(t0)
		mv t3, s4
		addi t3, t3, -1
		li t4, 6
		mul t3, t3, t4
		add t0, t3, t0
		
		# load location of all objects
		la t5, character
		lb t6, 0(t0)
		sb t6, 0(t5)
		lb t6, 1(t0)
		sb t6, 1(t5)
		la t5, box
		lb t6, 2(t0)
		sb t6, 0(t5)
		lb t6, 3(t0)
		sb t6, 1(t5)
		la t5, target
		lb t6, 4(t0)
		sb t6, 0(t5)
		lb t6, 5(t0)
		sb t6, 1(t5)
		
		# add the objects and print board
		jal createBoard
		jal addObjects
		jal printBoard
		
		addi s4, s4, 1
		j replayLoop
	
	endreplayLoop:
	j doneReplay
	
	
	
multiplayer:
	# loops until player gives valid player amount
	multiplayerMenuLoop:
		# ask user for number of players
		la t3, playerAmountPrompt
		mv a0, t3
		li a7, 4
		ecall
		
		# store number of players
		li a7, 5
		ecall
		mv s1, a0
		
		# restart if 0 players selected
		li a0, 0
		beq a0, s1, multiplayerMenuLoop
		
		# create array for moves and players
		li a7, 9
		mv a0, s1
		ecall
		mv s3, a0 # s3 - movesArray
		
		# s0 - stores sp offset for replay storage
		mul t0, t1, t2
		slli s0, t0, 2
		addi s0, s0, -1
		
		li a7, 9
		mv a0, s1
		ecall
		mv s4, a0 # s4 - playersArray

		li s2, 1
		li s11, 1
		jal generation
		multiplayerLoop:
			bgt s2, s1, endMultiplayer # if players done then
			li s5, 0
			
			mv t5, a0
			# print divider
			la t3, dividerPrompt
			mv a0, t3
			li a7, 4
			ecall
			
			# print which player is going
			la a0, multiplayerTurnPrompt1
			li a7, 4
			ecall

			mv a0, s2
			li a7, 1
			ecall

			la a0, multiplayerTurnPrompt2
			li a7, 4
			ecall
			mv a0, t5
			
			li s10, 0 # keeps track of moves
			j gameLoop
			doneGame:
				# store player and num moves in array
				mv t0, s3
				add t0, t0, s2
				addi t0, t0, -1
				sb s10, 0(t0)
				mv t0, s4
				add t0, t0, s2
				addi t0, t0, -1
				sb s2, 0(t0)
				
				addi s2, s2, 1
				
				# all players play on same board
				resetBoard:
					
				# get original generation
				la t0, tournamentBoard
				la t5, character
				lb t6, 0(t0)
				sb t6, 0(t5)
				lb t6, 1(t0)
				sb t6, 1(t5)
				la t5, target
				lb t6, 2(t0)
				sb t6, 0(t5)
				lb t6, 3(t0)
				sb t6, 1(t5)
				la t5, box
				lb t6, 4(t0)
				sb t6, 0(t5)
				lb t6, 5(t0)
				sb t6, 1(t5)
				
				j multiplayerLoop

endMultiplayer:

	# determine winner
	mv a0, s3 # number of moves array
	mv a1, s4 # player array
	mv a2, s1 # number of players
	# sorts the players and number of moves
	jal sortArrays
	
	# get dimensions
	la t0, gridsize
	lb t2, 0(t0) # column
	lb t1, 1(t0) # row

	mv a3, a0
	lb t0, 0(a1)
	la t3, bestPlayer
	sb t0, 0(t3)
	
	mv t5, a0
	# print divider
	la t3, dividerPrompt
	mv a0, t3
	li a7, 4
	ecall
	mv a0, t5
	
	# Print winners
	li t0, 1
	la a0, multiplayerWinnerPrompt1
	li a7, 4
	ecall
	
	scoreboardLoop:
		# loop to print all players
		bgt t0, s1, endScoreboardLoop
		
		# print the player and score
		mv a0, t0
		li a7, 1
		ecall
		
		la a0, multiplayerWinnerPrompt2
		li a7, 4
		ecall
		
		lb a0, 0(a1)
		li a7, 1
		ecall
		addi a1, a1, 1
		addi t0, t0, 1
		
		la a0, multiplayerWinnerPrompt3
		li a7, 4
		ecall
		
		lb a0, 0(a3)
		li a7, 1
		ecall
		addi a3, a3, 1
		
		la a0, newline
		li a7, 4
		ecall
		j scoreboardLoop
	
	endScoreboardLoop:
	mv t5, a0
	# print divider
	la t3, dividerPrompt
	mv a0, t3
	li a7, 4
	ecall
	mv a0, t5
	
	# asks if user wants replay
	askReplay:
		li a7, 4
		la a0, replayPrompt
		ecall

		li a7, 12
		ecall
		mv s5, a0
		li s4, 121
		beq s5, s4, replayMode
		li s4, 110
		beq s5, s4, skipReplay
		
		mv t5, a0
		# improper input prompt
		la t3, errorPrompt2
		mv a0, t3
		li a7, 4
		ecall
		mv a0, t5
		
		j askReplay

	# replay mode
	replayMode:
		mv t5, a0
		# print divider
		la t3, dividerPrompt
		mv a0, t3
		li a7, 4
		ecall
		mv a0, t5

		j replay
		
		mv t5, a0
		# print divider
		la t3, dividerPrompt
		mv a0, t3
		li a7, 4
		ecall
		mv a0, t5

		doneReplay:
	
	skipReplay:

	li s11, 0
	j menuLoop

exit:
	mv t5, a0
	# print exit prompt
	la t3, exitPrompt
	mv a0, t3
	li a7, 4
	ecall
	mv a0, t5

    li a7, 10
    ecall

    
# --- HELPER FUNCTIONS ---
# Feel free to use, modify, or add to them however you see fit.
     
# Arguments: an integer MAX in a0
# Return: A number from 0 (inclusive) to MAX (exclusive)
notrand:
    mv t0, a0
    li a7, 30
    ecall             # time syscall (returns milliseconds)
    remu a0, a0, t0   # modulus on bottom bits 
    li a7, 32
    ecall             # sleeping to try to generate a different number
    jr ra

# Arguments: an integer MAX in a0
# Return: A number from 1 (inclusive) to MAX (inclusive)
# Reference:
# Linear congruential generator by Derrick H. Lehmer
# [1] William L. Dunn. 2012. Exploring Monte Carlo Methods (1st ed.).
# Elsevier, Amsterdam, Boston.
rand:
	# get the multiplier
	mv t2, a0
	mv tp, ra
	jal notrand
	mv t0, a0
	# get the increment
	mv a0, t2
	jal notrand
	mv a1, a0
	mv a0, t2
	# get the seed
    la t1, seed
    lw t1, 0(t1)

    # Generate next random number using LCG
    mul t1, t1, t0
    add t1, t1, a1
    rem t1, t1, a0
	
	# Update seed
	la t0, seed
    sw t1, 0(t0)

    # Return random number
    mv a0, t1
	
	# reset t1 and t2
	la t0, gridsize
	lb t2, 0(t0) # column
	lb t1, 1(t0) # row

	# add 1 since 1 to max inclusive
	addi a0, a0, 1
	mv ra, tp
    jr ra
	

# Arguments (x1, y1) and (x2, y2) in a1,a2,a3,a4
# Return: If the coordinates match
equalCoordinate:
    beq a1, a3, checkY      # If x1 == x2, check y coordinates
    li a0, 1                 # x1 != x2, return 1
    jr ra
checkY:
    beq a2, a4, pointsEqual # If y1 == y2, points are equal
    li a0, 1                 # y1 != y2, return 1
    jr ra
pointsEqual:
    li a0, 0                 # Points are equal, return 0
    jr ra

# Arguments arrayMoves, arrayPlayers, size of array in a0,a1,a2
# Return: arrayPlayers ordered by the coresponding score in arrayMoves in increasing moves
sortArrays:
    addi a3, x0, 0          # i = 0, for outer loop

outerLoopSort:
    addi a4, x0, 0          # j = 0, for inner loop
    add a5, a2, x0
    addi a5, a5, -1         # a5 is breaking condition for inner loop

innerLoopSort:
    bge a4, a5, endOuterLoopSort  # If j >= a5, break the outer loop

    # Load score of player j
    mv a6, a4
    add a7, a0, a6
    lb a6, 0(a7)

    # Load score of player j + 1
    addi t0, a4, 1
    add a7, a0, t0
    lb t0, 0(a7)

    # If scores player j > player j + 1, swap them
    blt a6, t0, notSwapping
	bne a6, t0, swapPlayers
	
	# check player indices if scores are same
	add a6, a1, a4
    addi a7, a4, 1
    add a7, a1, a7
    lb t1, 0(a6)
    lb t2, 0(a7)
    blt t1, t2, notSwapping
	
	swapPlayers:
		# Swap scores of player ] and j + 1
		sb a6, 0(a7)
		addi a7, a7, -1
		sb t0, 0(a7)

		# Swap the players array elements
		add a6, a1, a4
		lb t1, 0(a6)
		addi t0, a4, 1
		add a6, a1, t0
		lb t0, 0(a6)

		# Swap player j and j + 1
		sb t1, 0(a6)
		addi a6, a6, -1
		sb t0, 0(a6)

notSwapping:
    addi a4, a4, 1          # Increment j
    j innerLoopSort         # Repeat inner loop

endOuterLoopSort:
    addi a3, a3, 1             # Increment i
    blt a3, a5, outerLoopSort  # If i not at end, repeat outer loop

    jr ra
