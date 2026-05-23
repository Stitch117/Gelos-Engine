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
script.direction = "right"

--Start called on begin play
function script.Start(gameObject)
   
end

--Called wh two objects collide. other is the object collided with. type of collision is direction. 0 is up, 1 is right, 2 is down, 3 is left
function script.OnCollisionEnter2D(gameObject, other, typeOfCollision)
   GetName(other)
   if ObjectName == "Player" then 
      SetScriptVar("Player", "star", true)
      SetScriptVar("Player", "starTimer", 720)
      PauseSoundIndex(1)
      PlaySoundIndex(5)
      SetDeleteFlag(gameObject, true)
   elseif typeOfCollision == 1 then
      SetVelocity(gameObject, 0, 0, 0)
      script.direction = "right"
   elseif typeOfCollision == 3 then
      SetVelocity(gameObject, 0, 0, 0)
      script.direction = "left"
   elseif typeOfCollision == 0 then
      AddForce(gameObject, 0, 150, 0)
   end
end

--NEEDED, DO NOT DELETE! called every frame
function script.Update(gameObject)
   if script.direction == "left" then
      AddForce(gameObject, -1, 0, 0)
   elseif script.direction == "right" then
      AddForce(gameObject, 1, 0, 0)
   end 
end

return script
