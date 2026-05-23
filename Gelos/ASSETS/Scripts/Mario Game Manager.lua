--Functions:
--print(string)
--CreateObject(string: filename, posX, posY, posZ)
--DeleteObject(GameObject)
--DeleteObjectFlag(GameObject, bool)  -  Set flag to delete at end of update to not break vector
--AddForce(GameObject, x, y, z)
--GetPosition(GameObject)  defines varibales ObjectPositionX, ObjectPositionY and ObjectPositionZ to the position of the gameobject
--SetPosition(GameObject, x, y, z)
--SetScale(GameObject, x, y, z)

--32 pixels is one tile, But AddForce(object, 1, 0, 0) will move ONE TILE to the right

--gameObject is a reference to the obejct with the script attached


local script = {}
script.Timer = 24000
script.totalSeconds = 0

--Start called on begin play
function script.Start(gameObject)
   RegisterScript("Game Manager", script) 
end

--Called wh two objects collide. other is the object collided with. type of collision is direction. 0 is up, 1 is right, 2 is down, 3 is left
function script.OnCollisionEnter2D(gameObject, other, typeOfCollision)

end

--NEEDED, DO NOT DELETE! called every frame
function script.Update(gameObject)
   local playerWon = GetScriptVar("Player", "hasWon")
   if script.Timer > 0 and playerWon == false then
      script.Timer = script.Timer - 1
   elseif script.Timer <= 0 then
      local PlayerHealth = GetScriptVar("Player", "health")
      SetScriptVar("Player", "health", PlayerHealth - 1)
      SetPosition(other, -7, -0.25, 0)
      script.Timer = 24000
   end

   script.totalSeconds = script.Timer / 60

   SetUIText(2, script.totalSeconds)

   
end

return script
