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

script.isBig = false
script.health = 5
script.coins = 0
script.hasWon = false
script.winAudioBool = false
script.GameOver = false
script.star = false
script.starTimer = 0
script.Iframes = false
script.IFrameTimer = 0
script.justDied = false
script.diedTimer = 0
script.VibrationTimer = 0

--Start called on begin play
function script.Start(gameObject)
   RegisterScript("Player", script) 
end


--Called wh two objects collide. other is the object collided with. type of collision is direction. 0 is up, 1 is right, 2 is down, 3 is left
function script.OnCollisionEnter2D(gameObject, other, typeOfCollision)
   

end


--NEEDED, DO NOT DELETE! called every frame
function script.Update(gameObject)

   if script.isBig == true then
      SetScale(gameObject, 0.75, 1.5, 1.25)
   else
      SetScale(gameObject, 0.5, 1.0, 0.75)
   end

   if script.hasWon == true then
      if script.winAudioBool == false then
         script.winAudioBool = true
         PauseSoundIndex(1)
         PlaySoundIndex(4)
      end 
      GetPosition(gameObject)
      if ObjectPositionX < 233.5 and ObjectPositionY <= 1 then
         SetPosition(gameObject, ObjectPositionX + 0.05, ObjectPositionY, ObjectPositionZ)
      elseif ObjectPositionX >= 233.5 then
         if script.GameOver == false then
            script.GameOver = true
            CreateObject("Castle Flag", 233, 4.75, 0)
         end
      end
   end

   --100 coins gives a 1-UP
   if script.coins >= 100 then
      script.health = script.health + 1
      script.coins = script.coins - 100
   end

   --if out of lives then reset coins
   if script.health <= 0 then
      script.health = 5
      script.coins = 0
   end


   if script.starTimer > 0 then
      script.starTimer = script.starTimer - 1
   else 
      ResumeSoundIndex(1)
      script.star = false
   end

   if script.diedTimer > 0 then
      script.justDied = true
      script.diedTimer = script.diedTimer - 1
   else 
      script.justDied = false
   end

   if script.IFrameTimer > 0 then
      script.IFrameTimer = script.IFrameTimer - 1
   else
      script.Iframes = false
   end

   GetInput(gameObject)

   GetIsOnFloor(gameObject)

   if LastInput == 4 and IsOnFloor == true then
      PlaySoundIndex(3)
   end

   --vibration
   if script.VibrationTimer > 0 then
      SetVibration(true)
      script.VibrationTimer = script.VibrationTimer - 1
   elseif script.VibrationTimer <= 0 then
      SetVibration(false)
   end


   --UI
   SetUIText(1, script.health)
   SetUIText(0, script.coins)

   --camera movement
   GetPositionCamera(0)
   local cameraX = ObjectPositionX
   GetPosition(gameObject)
   if (ObjectPositionX > cameraX + 10) then
      MoveCamera(0, 0.1, 0, 0)
   elseif (ObjectPositionX < cameraX - 13) then
      MoveCamera(0, -0.1, 0, 0)
   end


   --animator
   GetVelocity(gameObject)
   if ObjectVelocityY < 1.0 and ObjectVelocityY > -1.0 then
      if ObjectVelocityX > 0 then
        SetAnimationState(gameObject, "Walk Right")
      else
        SetAnimationState(gameObject, "Walk Left")
      end
   else 
      if ObjectVelocityX > 0 then
        SetAnimationState(gameObject, "Jump Right")
      else
        SetAnimationState(gameObject, "Jump Left")
      end
   end

   if ObjectVelocityX > -0.1 and ObjectVelocityX < 0.1 then
     SetAnimationState(gameObject, "Default")
   end
   
end

return script
