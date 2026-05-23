--Functions:
--print(string)
--CreateObject(string: filename, posX, posY, posZ)
--DeleteObject(GameObject)
--AddForce(GameObject, x, y, z)
--GetPosition(GameObject)  defines varibales ObjectPositionX, ObjectPositionY and ObjectPositionZ to the position of the gameobject
--SetPosition(GameObject, x, y, z)

--32 pixels is one tile, But AddForce(object, 1, 0, 0) will move ONE TILE to the right

--gameObject is a reference to the obejct with the script attached

local script = {}
script.direction = "left"
script.moving = false

--Start called on begin play
function script.Start(gameObject)
   RegisterScript("Shell", script)
end


--Called wh two objects collide. other is the object collided with. type of collision is direction. 0 is up, 1 is right, 2 is down, 3 is left
function script.OnCollisionEnter2D(gameObject, other, typeOfCollision)
   GetName(other)
   local PlayerIsInvulnerable = GetScriptVar("Player", "star")
   local PlayerIsIFrames = GetScriptVar("Player", "Iframes")
   if ObjectName == "Player" and typeOfCollision == 2 then 
      GetPosition(gameObject)
      local shellPosX = ObjectPositionX
      GetPosition(other)
      if shellPosX <= ObjectPositionX then
         script.direction = "left"
      else
         script.direction = "right"
      end

      if script.moving == false then
         script.moving = true
      else
         script.moving = false
         SetVelocity(gameObject, 0, 0, 0)
      end

      AddForce(other, 0, 150, 0)

      
   elseif ObjectName == "Player" and PlayerIsInvulnerable == true then 
      if script.direction == "right" then
         script.direction = "left"
         script.moving = true
      else
         script.direction = "right"
         script.moving = true
      end
      
      
   elseif ObjectName == "Player" and PlayerIsInvulnerable == false and PlayerIsIFrames == false and script.moving == true then
      local PlayerIsBig= GetScriptVar("Player", "isBig")
      if PlayerIsBig == true then
         SetScriptVar("Player", "isBig", false)
         SetScriptVar("Player", "VibrationTimer", 60)
      else 
         local PlayerHealth = GetScriptVar("Player", "health")
         SetScriptVar("Player", "health", PlayerHealth - 1)
         SetScriptVar("Player", "diedTimer", 3)
         SetPosition(other, -7, -0.25, 0)
         SetScriptVar("Game Manager", "Timer", 24000)
         SetScriptVar("Player", "VibrationTimer", 60)

         --reset enemies
         EnemiesToReset = GetAllObjectsWithName("Goomba")

         for i = 1, #EnemiesToReset, 1 do
            SetDeleteFlag(EnemiesToReset[i], true)
         end

         EnemiesToReset = GetAllObjectsWithName("Koopa")

         for i = 1, #EnemiesToReset, 1 do
            SetDeleteFlag(EnemiesToReset[i], true)
         end

         EnemiesToReset = GetAllObjectsWithName("Shell")

         for i = 1, #EnemiesToReset, 1 do
            SetDeleteFlag(EnemiesToReset[i], true)
         end

         PowerUpsToReset = GetAllObjectsWithName("Mushroom")
         
         for i = 1, #PowerUpsToReset, 1 do
            SetDeleteFlag(PowerUpsToReset[i], true)
         end
         
         PowerUpsToReset = GetAllObjectsWithName("Star")
         
         for i = 1, #PowerUpsToReset, 1 do
            SetDeleteFlag(PowerUpsToReset[i], true)
         end
         
         PowerUpsToReset = GetAllObjectsWithName("Coin")
         
         for i = 1, #PowerUpsToReset, 1 do
            SetDeleteFlag(PowerUpsToReset[i], true)
         end

         BlockToReset = GetAllObjectsWithName("Brick Block")
         
         for i = 1, #BlockToReset, 1 do
            SetDeleteFlag(BlockToReset[i], true)
         end

         BlockToReset = GetAllObjectsWithName("Brick Block - coin")
         
         for i = 1, #BlockToReset, 1 do
            SetDeleteFlag(BlockToReset[i], true)
         end

         --coins reset
         CreateObject("Coin", 62, -18, 0)
         CreateObject("Coin", 63, -18, 0)
         CreateObject("Coin", 64, -18, 0)
         CreateObject("Coin", 65, -18, 0)
         CreateObject("Coin", 66, -18, 0)
         CreateObject("Coin", 67, -18, 0)
         CreateObject("Coin", 68, -18, 0)
         CreateObject("Coin", 62, -17, 0)
         CreateObject("Coin", 63, -17, 0)
         CreateObject("Coin", 64, -17, 0)
         CreateObject("Coin", 65, -17, 0)
         CreateObject("Coin", 66, -17, 0)
         CreateObject("Coin", 67, -17, 0)
         CreateObject("Coin", 68, -17, 0)
         CreateObject("Coin", 63, -16, 0)
         CreateObject("Coin", 64, -16, 0)
         CreateObject("Coin", 65, -16, 0)
         CreateObject("Coin", 66, -16, 0)
         CreateObject("Coin", 67, -16, 0)


         --enemies reset 
         CreateObject("Goomba", 13.5, -0.2, 0)
	      CreateObject("Goomba", 33.7, -0.2, 0)
	      CreateObject("Goomba", 50.6, -0.2, 0)
	      CreateObject("Goomba", 52.8, -0.2, 0)
	      CreateObject("Goomba", 89.3, 8.1, 0)
	      CreateObject("Goomba", 87, 8.1, 0)
	      CreateObject("Goomba", 102.7, -0.2, 0)
	      CreateObject("Goomba", 104.7, -0.2, 0)
	      CreateObject("Goomba", 125.7, -0.2, 0)
	      CreateObject("Goomba", 127.7, -0.2, 0)
	      CreateObject("Goomba", 137.2, -0.2, 0)
	      CreateObject("Goomba", 139, -0.2, 0)
	      CreateObject("Goomba", 143.4, -0.2, 0)
	      CreateObject("Goomba", 145.4, -0.2, 0)
	      CreateObject("Goomba", 202.3, -0.2, 0)
	      CreateObject("Goomba", 200.2, -0.2, 0)
	      CreateObject("Koopa", 114.1, -0.2, 0)
         
          --brick reset
	      CreateObject("Brick Block", 11, 3, 0)
	      CreateObject("Brick Block", 13, 3, 0)
	      CreateObject("Brick Block", 15, 3, 0)
	      CreateObject("Brick Block", 81, 3, 0)
	      CreateObject("Brick Block", 83, 3, 0)
	      CreateObject("Brick Block", 84, 7, 0)
	      CreateObject("Brick Block", 85, 7, 0)
	      CreateObject("Brick Block", 86, 7, 0)
	      CreateObject("Brick Block", 87, 7, 0)
	      CreateObject("Brick Block", 88, 7, 0)
	      CreateObject("Brick Block", 89, 7, 0)
	      CreateObject("Brick Block", 90, 7, 0)
	      CreateObject("Brick Block", 91, 7, 0)
	      CreateObject("Brick Block", 92, 7, 0)
	      CreateObject("Brick Block", 96, 7, 0)
	      CreateObject("Brick Block", 97, 7, 0)
	      CreateObject("Brick Block", 98, 7, 0)
	      CreateObject("Brick Block - coin", 99, 3, 0)
	      CreateObject("Brick Block", 107, 3, 0)
	      CreateObject("Brick Block", 130, 3, 0)
	      CreateObject("Brick Block", 133, 7, 0)
	      CreateObject("Brick Block", 134, 7, 0)
	      CreateObject("Brick Block", 135, 7, 0)
	      CreateObject("Brick Block", 140, 7, 0)
	      CreateObject("Brick Block", 143, 7, 0)
	      CreateObject("Brick Block", 141, 3, 0)
	      CreateObject("Brick Block", 142, 3, 0)
	      CreateObject("Brick Block", 192, 3, 0)
	      CreateObject("Brick Block", 193, 3, 0)
	      CreateObject("Brick Block", 195, 3, 0)

      end
      
      SetScriptVar("Player", "Iframes", true)
      SetScriptVar("Player", "IFrameTimer", 180)
      
      if script.direction == "right" then
         script.direction = "left"
      else
         script.direction = "right"
      end
      
      
   elseif ObjectName == "Goomba" then
      SetDeleteFlag(other)
      
   elseif typeOfCollision == 1 then
      SetVelocity(gameObject, 1, 0, 0)
      script.direction = "right"
      script.moving = true
   elseif typeOfCollision == 3 then
      SetVelocity(gameObject, -1, 0, 0)
      script.direction = "left"
      script.moving = true
   end
end


--NEEDED, DO NOT DELETE! called every frame
function script.Update(gameObject)
   if script.direction == "left" and script.moving == true then
      AddForce(gameObject, -3, 0, 0)
   elseif script.direction == "right" and script.moving == true then
      AddForce(gameObject, 3, 0, 0)
   end 

end

return script
