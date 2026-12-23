local function insideEllipse(px,py,cx,cy,rx,ry)
  local dx = (px-cx) / rx
  local dy = (py-cy) / ry
  return dx* dx+dy * dy <=1
end


function love.draw()
  love.graphics.setColor(0.2, 0.8, 0.2)
  love.graphics.rectangle("fill", 0, 0, 800, 600)

  --oval road
  love.graphics.setColor(0.2, 0.2, 0.24)
  love.graphics.ellipse("fill", 400, 350, 350, 230)

  love.graphics.setColor(0.2, 0.8, 0.2)
  love.graphics.ellipse("fill", 400, 350, 220, 110)

  love.graphics.setColor(1, 1, 1)
  --left
  love.graphics.draw(grandstand, 20, 100, -0.5, 5, 5)
  --Middle
  love.graphics.draw(grandstand, 320, 5, 0, 5, 5)
  --Right
  love.graphics.draw(grandstand, 650, 35, 0.5, 5, 5)

  local w, h = carImg:getDimensions()
  love.graphics.setColor(1,1,1)
  love.graphics.draw(carImg, car.x, car.y, car.angle, 5, 5, w/2, h/2)

end

function love.load()
  love.graphics.setDefaultFilter("nearest","nearest")
  grandstand = love.graphics.newImage("sprites/Grandstand.png")

  carImg = love.graphics.newImage("sprites/Blue car.png")
  car = { x= 400, y=470, angle = 0, vx = 0, vy=0, steer =0}
end

function love.update(dt)
  dt = math.min(dt,1/30)
  local gas = love.keyboard.isDown("up", "w")
  local brake = love.keyboard.isDown("down", "s")
  local left = love.keyboard.isDown("left", "a")
  local right = love.keyboard.isDown("right", "d")
  local handbrake = love.keyboard.isDown("space")

  local range = (right and 1 or 0) - (left and 1 or 0)
  car.steer = car.steer + (range - car.steer) * math.min(1,dt*9)

  local fx = math.cos(car.angle)
  local fy = math.sin(car.angle)
  local forward = car.vx * fx + car.vy * fy
  local turn = math.max(-1, math.min(1, forward/140))
  local turnrate = 1.6
  if handbrake then
    turnrate = 3.2
  end
  car.angle = car.angle + car.steer *turnrate * turn * dt

  fx = math.cos(car.angle)
  fy = math.sin(car.angle)
  local sx = -fy
  local sy = fx
  forward = car.vx * fx+ car.vy * fy
  local side = car.vx * sx + car.vy * sy

  if gas then
    forward = forward +  40 + dt 
  end
  if brake then
    if forward > 5 then
      forward = math.max(0, forward - 750 * dt)
    else
      forward = math.max(-150, forward - 250 * dt)
    end
  end

  local OnTrack = insideEllipse(car.x, car.y, 400, 350, 350, 230) and not insideEllipse(car.x, car.y, 400, 350, 220, 110)
  forward = forward * math.exp(-(onTrack and 0.9 or 3.2) * dt)

  local grip = 10
  if gas  and forward > 240 then
    grip = 6
  end
  if handbrake then 
    grip = 1.3
  end
  side = side * math.exp(-grip * dt)

  car.vx = fx * forward + sx * side
  car.vy = fy * forward + sy * side
  car.x = car.x + car.vx * dt
  car.y = car.y + car.vy * dt
end
  
  
  










