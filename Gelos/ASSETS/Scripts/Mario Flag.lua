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

--Start called on begin play
function script.Start(gameObject)
   
end

--Called wh two objects collide. other is the object collided with. type of collision is direction. 0 is up, 1 is right, 2 is down, 3 is left
function script.OnCollisionEnter2D(gameObject, other, typeOfCollision)
   GetName(other)
   if ObjectName == "Player" then 
      SetVelocity(other, 0, 0, 0)
      SetScriptVar("Player", "hasWon", true)
      SetController(other, false)
      GetPosition(other)
      if ObjectPositionY > 0.75 then
         SetPosition(other, ObjectPositionX, ObjectPositionY - 0.05, ObjectPositionZ)
      end
   end
end

--NEEDED, DO NOT DELETE! called every frame
function script.Update(gameObject)
   
end

return script
