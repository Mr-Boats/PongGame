Ball = Class{}

function Ball:init(x, y, width, height)
  self.x = x
  self.y = y 
  self.width = width
  self.height = height
  
  --Variables for velocity
  self.xVel = math.random(2) == 1 and -100 or 100 --ternary operator
  self.yVel = math.random(2) == 1 and math.random(-80, -100) or math.random(80, 100)
  
  self.center = y + height/2
end

--Handles the bouncing on paddles
function Ball:collides(paddle)
  --Using the concept of AABB collision
  
  --This functions checks if the ball is 'not colliding' with the paddle
  if self.x > paddle.x + paddle.width or paddle.x > self.x + self.width then
        return false
  end
  
  if self.y > paddle.y + paddle.height or paddle.y > self.y + self.height then
        return false
  end 
  
  -- if all those conditions are not met, the ball is colliding with the paddle
  -- therefore, return true
  return true
  
end


function Ball:reset()
  self.x = VIRTUAL_WIDTH / 2 - 2
  self.y = VIRTUAL_HEIGHT / 2 - 2
  self.yVel = math.random(2) == 1 and -100 or 100
  self.xVel = math.random(-50, 50)
end

function Ball:update(dt)
  self.x = self.x + self.xVel * dt
  self.y = self.y + self.yVel * dt
  self.center = self.y + self.height / 2
end

function Ball:render()
  love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
end