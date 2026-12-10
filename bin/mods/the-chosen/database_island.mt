
@:WyvernGate = import(:'wyvern-gate.mt');
@:Island = WyvernGate.Map.Island
@:random = WyvernGate.Core.Random;

return ::{
  Island.database.newEntry(
    data : {
      id : 'thechosen:island-of-fire',
      
      landmarks : random.Quota.create(
        required : [
          'thechosen:shrine-of-fire',
          'base:wyvern-gate',
        ]
      ),      
      
      biomes : random.Quota.create(
        required : [
          'base:mountains',
          'base:mountains',
          'base:mountains',
          'base:mountains',
          'base:mountains'
        ]
      ),
      
      events : random.Quota.create(),
      
      minSize : 20,//80,
      maxSize : 20, //130,
      
      traits : Island.TRAIT.DIVERSE | Island.TRAIT.SPECIAL,
      
      overrideSpecies : empty,
      overrideNativeCreatures : empty,
      overridePossibleEvents : empty,
      overrideClimate : empty,  
    }
  )    
  
  Island.database.newEntry(
    data : {
      id : 'thechosen:island-of-ice',
      landmarks : random.Quota.create(
        required : [
          'thechosen:shrine-of-ice',
          'base:wyvern-gate',
        ]
      ),      
      
      biomes : random.Quota.create(
        required : [
          'base:mountains',
          'base:mountains',
          'base:mountains',
          'base:mountains',
          'base:mountains'
        ]
      ),
      
      events : random.Quota.create(),

      minSize : 30,//80,
      maxSize : 40, //130,
      
      traits : Island.TRAIT.DIVERSE | Island.TRAIT.SPECIAL,
      
      overrideSpecies : empty,
      overrideNativeCreatures : empty,
      overridePossibleEvents : empty,
      overrideClimate : empty,  
    }
  )    


  Island.database.newEntry(
    data : {
      id : 'thechosen:island-of-thunder',
      minSize : 30,//80,
      maxSize : 40, //130,
      landmarks : random.Quota.create(
        required : [
          'thechosen:shrine-of-thunder',
          'base:wyvern-gate',
        ]
      ),      
      
      biomes : random.Quota.create(
        required : [
          'base:plains',
          'base:plains',
          'base:plains',
          'base:plains',
          'base:plains'
        ]
      ),
      
      events : random.Quota.create(),
      traits : Island.TRAIT.DIVERSE | Island.TRAIT.SPECIAL,
      
      overrideSpecies : empty,
      overrideNativeCreatures : empty,
      overridePossibleEvents : empty,
      overrideClimate : empty,  
    }
  )

  Island.database.newEntry(
    data : {
      id : 'thechosen:island-of-light',

      minSize : 30,//80,
      maxSize : 40, //130,
      landmarks : random.Quota.create(
        required : [
          'thechosen:shrine-of-thunder',
          'base:wyvern-gate',
        ]
      ),      
      
      biomes : random.Quota.create(
        required : [
          'base:wildflower',
          'base:wildflower',
          'base:wildflower',
          'base:wildflower',
          'base:wildflower'
        ]
      ),
      
      events : random.Quota.create(),      
      traits : Island.TRAIT.DIVERSE | Island.TRAIT.SPECIAL,
      
      overrideSpecies : empty,
      overrideNativeCreatures : empty,
      overridePossibleEvents : empty,
      overrideClimate : empty,  
    }
  )    
  


}
