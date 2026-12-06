t = 0
x = 15
y = 8
x_enemy = 10
y_enemy = 10
dir_x = 1
dir_y = 0
game_state = 1

score = 0
speed = 0
hp = 1

x_r = math.random(1, 28)
y_r = math.random(1, 15)

x_r_up = math.random(1, 28)
y_r_up = math.random(1, 15)

snake_body = {}
num_prev_body = 0
hp_updated = 0

-- variables for gold mode

gold_mode = 0
gold_fruit = {}
gold_reset = 20

-- variable if the snake is getting respawned or if it is new

respawn = 0 

pixel_map = {}
tails = {}

for i = 0,  29 do table.insert(pixel_map,i+1, i) end

function TIC()

	if game_state == 0 then 
		
		if hp > 0 then 
			RESPAWN()
		end

		print("Game over!", 84, 84) 
		
		if btnp(0) then 
			RESET() 
			num_prev_body = #snake_body
		end
		
	end

	if game_state == 1 then

		dir_x, dir_y = CHECK_MOVEMENT(dir_x, dir_y)

		if t%(9) == 0 then

			-- gold fruits

			if gold_reset == 0 and #gold_fruit == 0 then gold_mode = math.random(1, 2)
			elseif gold_reset > 0 then gold_reset = gold_reset - 1 end


			-- enemy

			r_x = math.random(0, 1)
			r_y = (r_x + 1) % 2

			dir = math.random(-1, 0)

			if dir == 0 then dir = 1 end

			if t%27 == 0 then 
				if x_enemy + dir * r_x > 28 or x_enemy + dir * r_x < 1 then 
					r_x = -1
				elseif y_enemy + dir * r_y > 15 or y_enemy + dir * r_y < 1 then 
					r_y = -1
				end 

				x_enemy = x_enemy + dir * r_x
				y_enemy = y_enemy + dir * r_y
			end

			-- increments of the steps

			x = x + dir_x
			y = y + dir_y

			-- checking for collision of enemy with snake

			for i = 1, #snake_body do 
				if x_enemy == snake_body[i][1] and y_enemy == snake_body[i][2] then
					game_state = 0
				end
			end

			-- checking for collision with the snake body itselfe

			for i = 2, #snake_body do
				if x == snake_body[i][1] and y == snake_body[i][2] then
					game_state = 0
				end
			end

			-- wall collision

			if x > 28 or x < 1 then 
				game_state = 0
			elseif y > 15 or y < 1 then 
				game_state = 0
			end

			-- draw the pre hp loss elements

			if num_prev_body > 0 then 
				table.insert(snake_body, {x, y})
				num_prev_body = num_prev_body - 1
			end
			
			if hp == 0 then game_state = 0 end

			-- movement of the snake

			table.remove(snake_body, snake_body.length)
			table.insert(snake_body, 1, {x, y})

			if gold_mode == 2 then 
				for i = 1, 2 do 
					table.insert(gold_fruit, {math.random(1, 28), math.random(1, 15)})
				end
				gold_reset = 20
				gold_mode = 1
			end

			-- gold fruit catch 

			for i, n in pairs(gold_fruit) do 
				if x == n[1] and y == n[2] then 
					table.insert(snake_body, {x, y})
					table.insert(snake_body, {x, y})
					
					score = score + 1

					table.remove(gold_fruit, i)
				end
			end

			-- body fruit catch

			if x == x_r and y == y_r then 
				x_r = math.random(1, 28)
				y_r = math.random(1, 15)
				
				table.insert(snake_body, {x, y})
				
				score = score + 1
				speed = speed + 1
			end

			-- hp fruit catch 
			
			if x == x_r_up and y == y_r_up then
				
				if hp < 4 then 

					x_r_up = math.random(1, 28)
					y_r_up = math.random(1, 15)
					
					hp = hp + 1

				end
			end

			cls(7)

			-- drawing the background

			DRAW_STAGE()

			-- drawing gold fruit

			if #gold_fruit > 0 then 
				for i, n in pairs(gold_fruit) do
					spr(23, 8*n[1], 8*n[2], 0, 1, 0, 0, 1, 1)
				end
			end

			-- drawing the snake
		
			for i, n in pairs(snake_body) do
				if i == 1 then spr(0,8*x,8*y,0,1.5,0,0,1,1)
				else spr(5, 8*n[1], 8*n[2], 0, 1.5, 0, 0, 1, 1)
				end
			end

			-- drawing the enemy

			spr(10, 8*x_enemy, 8*y_enemy, 0, 1, 0, 0, 1, 1)

			-- printing the stats


			print("Score: "..score, 95, 10)
			print("HP: "..hp, 20, 10)
			spr(16, 8*x_r, 8*y_r,0, 1, 0, 0, 1, 1)
			if hp < 4 then spr(6, 8*x_r_up, 8*y_r_up, 0, 1, 0, 0, 1, 1) end

		end

		-- pause button 
	
		if keyp(48) then 
			if game_state == 2 then game_state = 1
			elseif game_state == 1 then game_state = 2
			end
		end
			
		t=t+1
		
	end
	
	if game_state == 2 then
		cls(5)
		print("Pause", 95, 60)
	end
	
end

function DRAW_STAGE(t)

	-- draw the carpet

	count = 0

	carpet = 22

	if #gold_fruit > 0 then carpet = 25 end

	for i = 0, 29 do 
		for j = 0, 16 do 
			if count % 2 == 0 and j % 3 == 0 and i % 3 == 0 then spr(carpet, 8*i, 8*j,0, 3, 0, 0, 1, 1)
			elseif count % 2 == 1 and j % 3 == 0 and i % 3 == 0 then spr(carpet - 1, 8*i, 8*j,0, 3, 0, 0, 1, 1)
			end
			count = count + 1
		end
	end

	-- draw the edge

	spr(8, 8*0, 8*0,0, 1, 0, 0, 1, 1)
	spr(8, 8*29, 8*0,0, 1, 0, 1, 1, 1)
	spr(8, 8*0, 8*16,0, 1, 0, 3, 1, 1)
	spr(8, 8*29, 8*16,0, 1, 0, 2, 1, 1)

	count = 0

	for i = 0, 29 do 
		for j = 0, 16 do 

			if count % 2 == 1 then sp = 7
			else sp = 9
			end

			if j == 0 and i > 0 and i < 29 then spr(sp, 8*i, 8*0,0, 1, 0, 1, 1, 1) end 
			if j == 16 and i > 0 and i < 29 then spr(sp, 8*i, 8*16,0, 1, 0, 3, 1, 1) end 

			if i == 0 and j > 0 then spr(sp, 0, 8*j,0, 1, 0, 0, 1, 1) end
			if i == 29 and j > 0 then spr(sp, 8*29, 8*j,0, 1, 0, 2, 1, 1) end

			count = count + 1
		end 
	end

	for i = 1, 29 do 
		spr(7, 8*i, 8*0,0, 1, 0, 1, 1, 1)
	end

end

function RESET() 
	x = 15
	y = 8
	x_enemy = 10
	y_enemy = 10
	dir_x = 1
	dir_y = 0
	score = 0
	speed = 0
	hp = 1
	snake_body = {}
	game_state = 1
end

function CHECK_MOVEMENT(dir_x, dir_y)
	if btnp(0) then 
		dir_x = 0
		dir_y = -1
	elseif btnp(1) then 
		dir_x = 0
		dir_y = 1
	elseif btnp(2) then 
		dir_x = -1 
		dir_y = 0
	elseif btnp(3) then 
		dir_x = 1
		dir_y = 0
	end

	return dir_x, dir_y
end

function RESPAWN()
	hp_prev = hp - 1
	game_state = 1
	num_prev_body = #snake_body
	RESET()
	hp = hp_prev
	game_state = 1
end


-- <TILES>
-- 000:011111101cc11cc11c0110c11111111114133141111111111222222101222210
-- 001:eccccccccc888888caaaaaaaca888888cacccccccacc0ccccacc0ccccacc0ccc
-- 002:ccccceee8888cceeaaaa0cee888a0ceeccca0ccc0cca0c0c0cca0c0c0cca0c0c
-- 003:eccccccccc888888caaaaaaaca888888cacccccccacccccccacc0ccccacc0ccc
-- 004:ccccceee8888cceeaaaa0cee888a0ceeccca0cccccca0c0c0cca0c0c0cca0c0c
-- 005:0111111013131313313131311111111111111111111111111111111101111110
-- 006:0006000000055000044444404444c444433c4444443444444443444404444440
-- 007:eeefdf00fcfeed00efced000effeed00efefdc00feceed00efefd000ceefed00
-- 008:ddececefeefffcfdfdfedefeceecfeefffeeed0deced0f00edefe000ecced000
-- 009:eeefdf00fdfe0d00efded000ddfeef00efefc000fedeed00edffd000fdefef00
-- 010:0003300000c33c00003333002032230222222222002222000220022022000022
-- 016:0000020000002200000230000066660006666660065566600665566000666600
-- 017:cacccccccaaaaaaacaaacaaacaaaaccccaaaaaaac8888888cc000cccecccccec
-- 018:ccca00ccaaaa0ccecaaa0ceeaaaa0ceeaaaa0cee8888ccee000cceeecccceeee
-- 019:cacccccccaaaaaaacaaacaaacaaaaccccaaaaaaac8888888cc000cccecccccec
-- 020:ccca00ccaaaa0ccecaaa0ceeaaaa0ceeaaaa0cee8888ccee000cceeecccceeee
-- 021:5555555555555555555555555555555555555555555555555555555555555555
-- 022:7777777777777777777777777777777777777777777777777777777777777777
-- 023:4444444442422424042442400042240000044000000440000044440004444440
-- 024:9999999999999999999999999999999999999999999999999999999999999999
-- 025:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
-- </TILES>

-- <WAVES>
-- 000:00000000ffffffff00000000ffffffff
-- 001:0123456789abcdeffedcba9876543210
-- 002:0123456789abcdef0123456789abcdef
-- </WAVES>

-- <SFX>
-- 000:031803288338033803487349035a035a836b036b036d737d037e037f638003820393039573a603b703b783c703c703d773e793f703f703f793f703f7305000080000
-- 001:010001000100010001000100010001000100010001000100010001000100010001000100010001000100010001000100010001000100010001000100000000000000
-- 002:020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200000000000000
-- 003:030003000300030003000300030003000300030003000300030003000300030003000300030003000300030003000300030003000300030003000300000000000000
-- 004:040004000400040004000400040004000400040004000400040004000400040004000400040004000400040004000400040004000400040004000400000000000000
-- 005:050005000500050005000500050005000500050005000500050005000500050005000500050005000500050005000500050005000500050005000500000000000000
-- 006:01e701d501b401b301a201810160015f014e014d013d013c013c013b012b013b013b014b015b017c018d01ad01ce01df01d001e101e201f301f4010640b000000000
-- 016:040004000400040004000400040004000400040004000400040004000400040004000400040004000400040004000400040004000400040004000400000000000000
-- 017:050005000500050005000500050005000500050005000500050005000500050005000500050005000500050005000500050005000500050005000500000000000000
-- </SFX>

-- <PATTERNS>
-- 000:aff116100010b4411c100010a0001c833116933114400014b0001a980516100010000000aff116000000822116100010c00016933516100010000000b00014100010866118000000b0001a8ff114100010400014cff11af00018100010d44114000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
-- 001:100030a2213a100030c00032822132100030822132100030822132100030b22132100030b22132100030b2213210003092213210003092213410003092213ac22134100030c2213a000000c22134622138000000622138000000622134f2213c000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
-- 002:b33118000000b22118000010a33118000000a22118000010933118000000922118000010833118000000822118000010933118000000922118000010a33118000000a22118000010b33118000000b22118000010c33118000000c22118000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
-- 003:a22124100020733122100020a22120100020733122100020a22124100020733122100020a22120100020733122100020a22124100020733122100020a22120100020733122100020a22124100020733122100020a22120100020733122100020000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
-- 004:800016000010100010000000900016000000b00016000000b00016000000a00016000000900016000000400016000000400016000000600016000010800016000000800016000000600016000000600016000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
-- 005:800016000000000000100010800016000000000000100010000000000000000000000000000000000000000000000000800016000000000000000000800016000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
-- </PATTERNS>

-- <TRACKS>
-- 000:301000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000200
-- </TRACKS>

-- <PALETTE>
-- 000:1a1c2c5d275db13e53ef7d57ffcd75a7f07038b76425717929366f3b5dc941a6f673eff7f4f4f494b0c2566c86333c57
-- </PALETTE>

