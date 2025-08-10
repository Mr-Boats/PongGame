
--Lua's ver for importing
push = require 'push'
Class = require 'class'

--Importing the other classes
require 'Paddle'
require 'Ball'

-- Window sizes
WINDOW_WIDTH = 1024
WINDOW_HEIGHT = 576

VIRTUAL_WIDTH = 1024
VIRTUAL_HEIGHT = 576

-- Speed
PADDLE_SPEED = 500
SPD_RAMPUP = 1.05

-- Angle of the ball bounce
BOUNCE_ANGLE = 45

function love.load()
  --runs once
  --where stuff is initialized
  
  love.graphics.setDefaultFilter('nearest', 'nearest') -- point filter
  love.window.setTitle("Mr. Boat's Pong")
  
  math.randomseed(os.time()) -- RNG seed
  
  smallFont = love.graphics.newFont('balatro.ttf', 32)
  largeFont = love.graphics.newFont('balatro.ttf', 64)
  scoreFont = love.graphics.newFont('balatro.ttf', 64)
  love.graphics.setFont(smallFont)
  
  sounds = {
    ['paddle_hit'] = love.audio.newSource('sounds/Pickup4.wav', 'static'),
    ['score'] = love.audio.newSource('sounds/Boom.wav', 'static'),
    ['wall_hit'] = love.audio.newSource('sounds/Hit.wav', 'static')
  }
  
  -- initialize window with virtual resolution
  push:setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, WINDOW_WIDTH, WINDOW_HEIGHT, {
      fullscreen = false,
      resizable = true,
      vsync = true
  })
  
  player1Score = 0
  player2Score = 0
  
  servingPlayer = 1 --player 1 starts as a server
  
  player1 = Paddle(20, 250, 10, 100)
  player2 = Paddle(WINDOW_WIDTH - 25, 250, 10, 100)
  ball = Ball(VIRTUAL_WIDTH / 2 - 2, VIRTUAL_HEIGHT / 2 - 2, 10, 10)
  
  gameState = 'start' --state machine
  
end

function love.resize(w, h)
    push:resize(w, h)
end

function love.update(dt)
  
	if gameState == 'serve' then
    ball.yVel = math.random(-50, 50)
    if servingPlayer == 1 then
      ball.xVel = math.random(140, 200)
    else
      ball.xVel = -math.random(140, 200)
    end
    
  elseif gameState == 'play' then
    
    if ball:collides(player1) then
      ball.xVel = -ball.xVel * SPD_RAMPUP
      ball.x = player1.x + player1.width -- changed due to CS50 code being buggy
      --uses player1.width due to it being in the left side
      
      local offset = (ball.center - player1.center) / (player1.height / 2)
      
      local maxBounceAngle = math.rad(BOUNCE_ANGLE) -- in radians
      local speed = math.sqrt(ball.xVel^2 + ball.yVel^2) -- keep overall speed consistent
      local bounceAngle = offset * maxBounceAngle

      ball.xVel = speed * math.cos(bounceAngle)
      ball.yVel = speed * math.sin(bounceAngle)
      
      sounds['paddle_hit']:play()
    end

    if ball:collides(player2) then
      ball.xVel = -ball.xVel * SPD_RAMPUP
      ball.x = player2.x - ball.width
      -- calculates using ball.width due to the paddle being in the right side.
      -- this calculation is more consistent when changing the paddle sizes
      -- also related to how objects increase to the right when increasing width
      
      local offset = (ball.center - player2.center) / (player2.height / 2)
      
      local maxBounceAngle = math.rad(BOUNCE_ANGLE) -- in radians
      local speed = math.sqrt(ball.xVel^2 + ball.yVel^2) -- keep overall speed consistent
      local bounceAngle = offset * maxBounceAngle

      ball.xVel = -speed * math.cos(bounceAngle)
      ball.yVel = speed * math.sin(bounceAngle)
      
      sounds['paddle_hit']:play()
    end

    
  -- boundary collisions
    --top collision
    if ball.y <= 0 then
      ball.y = 0
      ball.yVel = -ball.yVel
      sounds['wall_hit']:play()
    end
    
    --bottom collision
    if ball.y >= VIRTUAL_HEIGHT - 5 then
      ball.y = VIRTUAL_HEIGHT - 5
      ball.yVel = -ball.yVel
      sounds['wall_hit']:play()
    end
    
  --Scoring
    -- Player 2 scores
    if ball.x < 0 then
      servingPlayer = 1
      player2Score = player2Score + 1
      
      sounds['score']:play()
    
      if player2Score == 10 then
        winningPlayer = 2
        gameState = 'done'
      else
        gameState = 'serve'
        ball:reset() --put back to the middle
      end
    end
    
    -- Player 1 scores
    if ball.x > VIRTUAL_WIDTH then
      servingPlayer = 2
      player1Score = player1Score + 1
      
      sounds['score']:play()
      
      if player1Score == 10 then
        winningPlayer = 1
        gameState = 'done'
      else
        gameState = 'serve'
        ball:reset()
      end
    end
  end
  
-- Movement
  -- Player 1
  if love.keyboard.isDown('w') then
    player1.yVel = -PADDLE_SPEED
  elseif love.keyboard.isDown('s') then
    player1.yVel = PADDLE_SPEED
  else
    player1.yVel = 0
  end
    
  -- Player 2
  if love.keyboard.isDown('up') then
    player2.yVel = -PADDLE_SPEED
  elseif love.keyboard.isDown('down') then
    player2.yVel = PADDLE_SPEED
  else
    player2.yVel = 0
  end
  
  -- Ball movement (only during 'play' state)
  if gameState == 'play' then
    ball:update(dt)
  end
  
  --Players can move no matter what state
  player1:update(dt)
  player2:update(dt)

end

function love.keypressed(key)
	if key == 'escape' then
    love.event.quit() --exit the game
  elseif key == 'enter' or key == 'return' then
    if gameState == 'start' then
      gameState = 'serve'
    elseif gameState == 'serve' then
      gameState = 'play'
    elseif gameState == 'done' then
      -- game restarts
      gameState = 'serve'

      ball:reset()

      -- reset scores to 0
      player1Score = 0
      player2Score = 0

      -- decide serving player as the opposite of who won
      if winningPlayer == 1 then
          servingPlayer = 2
      else
          servingPlayer = 1
      end
    end
  end
end

function love.draw()
  push:apply('start') --Manages virtual resolution rendering
	love.graphics.clear(0/255, 0/255, 0/255, 0/255)
  love.graphics.setFont(smallFont)
  
  displayScore()
  
  if gameState == 'start' then
    love.graphics.setFont(smallFont)
    love.graphics.printf('Welcome to Pong!', 0, 10, VIRTUAL_WIDTH, 'center')
    love.graphics.printf('Press Enter to begin!', 0, 50, VIRTUAL_WIDTH, 'center')
  elseif gameState == 'serve' then
    love.graphics.setFont(smallFont)
    love.graphics.printf('Player ' .. tostring(servingPlayer) .. "'s serve!", 
        0, 10, VIRTUAL_WIDTH, 'center')
    love.graphics.printf('Press Enter to serve!', 0, 50, VIRTUAL_WIDTH, 'center')
  elseif gameState == 'play' then
    --no display during play
  elseif gameState == 'done' then
    love.graphics.setFont(largeFont)
    love.graphics.printf('Player ' .. tostring(winningPlayer) .. ' wins!',
        0, 10, VIRTUAL_WIDTH, 'center')
    love.graphics.setFont(smallFont)
    love.graphics.printf('Press Enter to restart!', 0, 50, VIRTUAL_WIDTH, 'center')
  end
  
  player1:render()
  player2:render()
  ball:render()
  push:apply('end')
end

function displayScore()
  love.graphics.setFont(scoreFont)
  love.graphics.print(tostring(player1Score), VIRTUAL_WIDTH / 2 - 100, VIRTUAL_HEIGHT / 3)
  love.graphics.print(tostring(player2Score), VIRTUAL_WIDTH / 2 + 70, VIRTUAL_HEIGHT / 3)
end