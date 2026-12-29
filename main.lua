local function insideEllipse(px,py,cx,cy,rx,ry)
  -- is the area of the ellipse
  local dx = (px-cx) / rx
  local dy = (py-cy) / ry
  return dx* dx+dy * dy <=1
end

local laps = 0
local overCheckpoint = false
local finishFlagArea , checkpointBoxArea
local totalLaps = 5
local raceTime= 0
local raceState = false
local raceStart = 0
local endTime = 0
local penaltyTimer = 0
local sinking = false
local sinkTimer = 0
local SinkingTime = 1
local gameStart = false



local function inBox(px, py, b)
  return px >= b.x and px <= b.x + b.w and py>= b.y and py <= b.y + b.h
end


local function formatTime(t)
  --formats the time
  return string.format("%d:%05.2f", math.floor(t/60), t % 60)
end



function love.draw()

  if not gameStart then
  --starting background
  -- background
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
    
    love.graphics.draw(finishFlag, 330, 420, 0, 5, 7)
    
    love.graphics.draw(checkPoint, 330, 30,0, 5, 14)
    
    
    
    love.graphics.setColor(0.3, 0.7,0.8)
    love.graphics.ellipse("fill", 400, 350, 150, 60)
    
    love.graphics.setColor(0.2, 0.2,0.4)
    love.graphics.ellipse("fill", 400, 350,120, 40 )
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(lilyPad, 400, 300, 0, 4, 4)
    
    --Start screen  
    love.graphics.setColor(0.12, 0.15, 0.22)
    love.graphics.rectangle("fill", 230, 180, 350, 350)
    
    love.graphics.setColor(1, 0.84, 0.2)
    love.graphics.setLineWidth(10)
    love.graphics.rectangle("line", 230, 180, 350, 350)
    love.graphics.setLineWidth(1)

    love.graphics.setFont(driftRacerFont)
    love.graphics.setColor(1, 0.84, 0.2)
    love.graphics.printf("WELCOME TO DRIFT RACER!!",5, 250, 800, "center")
    love.graphics.setFont(startScreenFont)


    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Press Enter To Start",0, 290, 800, "center")
    love.graphics.printf("Controls - W A S D",0, 330, 800, "center")
    love.graphics.printf("Use Space to Drift", 0, 370, 800, "center")
    love.graphics.printf("Get the Fastest Time in 5 laps!!", 0, 410, 800, "center")
    love.graphics.setFont(smallFont)

    

    
    
    
    return 
  end
  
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

  love.graphics.draw(finishFlag, 330, 420, 0, 5, 7)

  love.graphics.draw(checkPoint, 330, 30,0, 5, 14)

 
  --pond in the middle
  love.graphics.setColor(0.3, 0.7,0.8)
  love.graphics.ellipse("fill", 400, 350, 150, 60)
  
  love.graphics.setColor(0.2, 0.2,0.4)
  love.graphics.ellipse("fill", 400, 350,120, 40 )
  
  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(lilyPad, 400, 300, 0, 4, 4)

  if penaltyTimer > 0 then
    --box to tell you you have a penalty
    love.graphics.setColor(0.11, 0.37, 0.53)
    love.graphics.setLineWidth(10)
    love.graphics.rectangle("line", 250, 10, 300, 50)
    love.graphics.setLineWidth(1)
    
    love.graphics.setColor(0.18, 0.56, 0.75)
    love.graphics.rectangle("fill", 250, 10, 300, 50)

    love.graphics.newFont(40)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Splash! +3 seconds", 250, 30, 300, "center")
    love.graphics.newFont(12)


  end

  
  

  --makes the car smaller as it is in the pond
  local w, h = carImg:getDimensions()
  local scale = 4
  local alpha = 1
  if sinking then
    local t = sinkTimer / SinkingTime
    alpha = 1-t
    scale = 4 * (1-t)
  end
  
  love.graphics.setColor(1,1,1, alpha)
  love.graphics.draw(carImg, car.x, car.y, car.angle, scale, scale, w/2, h/2)
  love.graphics.setColor(1, 1, 1, 1)

  love.graphics.setColor(1, 1, 1)
  love.graphics.print("Laps: " .. laps, 10, 10)

  love.graphics.setColor(1, 1, 1)
  love.graphics.print("Time: " .. formatTime(raceTime), 10, 30)

  if laps >= totalLaps then
    --End screen with results
    love.graphics.setColor(0.12, 0.15, 0.22)
    love.graphics.rectangle("fill", 250, 100, 300, 300)
    love.graphics.setColor(1, 0.84, 0.2)
    love.graphics.setLineWidth(10)
    love.graphics.rectangle("line", 250, 100, 300, 300)
    love.graphics.setLineWidth(1)

    love.graphics.setFont(bigFont)
    love.graphics.setColor(1, 0.84, 0.2)
    love.graphics.printf("FINISHED!", 0, 150 ,800, "center")
    love.graphics.setFont(midFont)

    
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(formatTime(endTime), 0, 230, 800,"center" )

    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Press R to Return", 0, 300 ,800, "center" )
    --love.graphics.printf("Finnished! " .. formatTime(endTime).. " Press R to restart", 0, 250, 800, "center")
    love.graphics.setFont(smallFont)
    
  end
  

end

function love.load()
  --fonts used in the code
  bigFont = love.graphics.newFont(40)
  midFont = love.graphics.newFont(28)
  smallFont = love.graphics.newFont(12)
  driftRacerFont = love.graphics.newFont(25)
  startScreenFont = love.graphics.newFont(22)
  love.graphics.setDefaultFilter("nearest","nearest")
  grandstand = love.graphics.newImage("sprites/Grandstand.png")
  finishFlag =  love.graphics.newImage("sprites/Finish.png")
  checkPoint = love.graphics.newImage("sprites/Checkpoint.png")
  carImg = love.graphics.newImage("sprites/Blue car.png")
  lilyPad = love.graphics.newImage("sprites/Liltypad.png")
  
  car = { x= 400, y=470, angle = 0, vx = 0, vy=0, steer =0}
  -- Hitbox for the two points
  finishFlagArea = { x = 380, y = 450, w = 30, h = 140}
  checkpointBoxArea = { x = 380, y = 114,  w = 30, h = 126}
  pondArea = {x= 400, y = 350, w = 150, h = 60}

end

local function restart()
  car = { x= 400, y=470, angle = 0, vx = 0, vy=0, steer =0}
  laps = 0
  overCheckpoint = false
  raceTime = 0
  raceState = false
  penaltyTimer = 0
  sinking = false
  sinkTimer = 0
end

local function penalty()

  overCheckpoint = false

  inPond = false
  raceStart  = raceStart - 3
  penaltyTimer = 1
  car = {x = 400, y = 470, angle = 0, vx = 0, vy = 0, steer = 0}
  
  
end

function love.keypressed(key)
  --commands to start and restart the game
  if not gameStart then
    if key == "return" then 
      gameStart = true
      restart()
    end
    return 
  end
  if key == "r" then
    restart()
  end
end




function love.update(dt)
  --raceTime = raceTime + dt
  dt = math.min(dt,1/30)
  if not gameStart then return end 
  local playing = laps < totalLaps
  --controles
  local gas = playing and love.keyboard.isDown("up", "w")
  local brake = playing and love.keyboard.isDown("down", "s")
  local left = playing and love.keyboard.isDown("left", "a")
  local right = playing and love.keyboard.isDown("right", "d")
  local handbrake = playing and love.keyboard.isDown("space")


  if penaltyTimer > 0 then
    penaltyTimer = penaltyTimer - dt
  end

  if not raceState and gas and laps < totalLaps then
    raceState = true
    raceStart = love.timer.getTime()
  end

  if raceState then 
    raceTime = love.timer.getTime() - raceStart
  end


    if not sinking and insideEllipse(car.x, car.y, 400, 350, 120, 40) then
    sinking = true
    sinkTimer = 0
    car.vx, car.vy = 0,0
  end

  if sinking then
    sinkTimer = sinkTimer + dt
    if sinkTimer >= SinkingTime then
      sinking = false
      penalty()

    end
    return
  end

  

  local range = (right and 1 or 0) - (left and 1 or 0)
  car.steer = car.steer + (range - car.steer) * math.min(1,dt*9)

  local fx = math.cos(car.angle)
  local fy = math.sin(car.angle)
  local forward = car.vx * fx + car.vy * fy
  local turn = math.max(-1, math.min(1, forward/60))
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
  --Max Speed of the car
  if gas then
    -- maybe too fast old was 20 + dt
    forward = forward +  780 * dt
  end
  if brake then
    if forward > 5 then
      forward = math.max(0, forward - 750 * dt)
    else
      forward = math.max(-150, forward - 250 * dt)
    end
  end

  local onTrack = insideEllipse(car.x, car.y, 400, 350, 350, 230) and not insideEllipse(car.x, car.y, 400, 350, 220, 110)
  forward = forward * math.exp(-(onTrack and 1.5 or 8) * dt)

  --changes the grip for better drift 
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

  if car.x < 20 then
    car.x = 20
    car.vx = 0
  end

  if car.x > 780 then
    car.x = 780
    car.vx = 0
  end

  if car.y < 20 then
    car.y = 20
    car.vy = 0
  end

  if car.y > 580 then
    car.y = 580
    car.vy = 0
  end



  
  if inBox(car.x, car.y , checkpointBoxArea) then
    overCheckpoint = true
  end

  if raceState and overCheckpoint and inBox(car.x, car.y, finishFlagArea) then
    laps = laps +1
    overCheckpoint = false
    if laps >= totalLaps then
      raceState = false
      endTime = raceTime
    end
  end





end













