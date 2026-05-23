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
script.TriggeredBool = false
script.Oppositcollision = false

--Start called on begin play
function script.Start(gameObject)
    
end

--Called wh two objects collide. other is the object collided with. type of collision is direction. 0 is up, 1 is right, 2 is down, 3 is left
function script.OnCollisionEnter2D(gameObject, other, typeOfCollision)
   if ObjectName == "Player" and typeOfCollision == 0 and script.TriggeredBool == false then
      script.TriggeredBool = true
      SetSpritePath(gameObject, "ASSETS/Mario Hit Block.png")
      GetPosition(gameObject)
      CreateObject("Self Collecting Coin", ObjectPositionX, ObjectPositionY + 1, ObjectPositionZ) --make Coin
      local PlayerCoins = GetScriptVar("Player", "coins") -- give player a coin in value
      SetScriptVar("Player", "coins", PlayerCoins + 1)
   end
   
end

--NEEDED, DO NOT DELETE! called every frame
function script.Update(gameObject)
   if script.Oppositcollision == true and script.TriggeredBool == false then
      script.TriggeredBool = true
      SetSpritePath(gameObject, "ASSETS/Mario Hit Block.png")
      GetPosition(gameObject)
      CreateObject("Self Collecting Coin", ObjectPositionX, ObjectPositionY + 1, ObjectPositionZ) --make Coin
      local PlayerCoins = GetScriptVar("Player", "coins") -- give player a coin in value
      SetScriptVar("Player", "coins", PlayerCoins + 1)
   end 


   if GetScriptVar("Player", "justDied") == true then
      script.TriggeredBool = false
      SetSpritePath(gameObject, "ASSETS/QuestionMarkBlock.png")
   end
end

return script
