Paddle = Class{}

function Paddle:init(x, y, width, height)
  self.x = x
  self.y = y
  self.width = width
  self.height = height
  
  self.yVel = 0 --movement speed
  self.center = y + height/2
end

function Paddle:update(dt)
  --Handling of collision
  if self.yVel < 0 then
    --Make sure it doesn't go into the negatives
    --Remember: +y is down, -y is up in LOVE2D
    self.y = math.max(0, self.y + self.yVel * dt)
  else
    -- have to minus the height from VIRTUAL
    self.y = math.min(VIRTUAL_HEIGHT - self.height, self.y + self.yVel * dt)
  end
  
  self.center = self.y + self.height / 2
end

-- to be called in love.draw
function Paddle:render()
  love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
end

