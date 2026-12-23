@:WyvernGate = import(:'wyvern-gate.mt');

@:Item = WyvernGate.Item
@:StatSet = WyvernGate.Util.StatSet
@:windowEvent = WyvernGate.Core.WindowEvent

@:Field = WyvernGate.Map.Field
@:Landmark = WyvernGate.Map.Landmark
@:DungeonMap = WyvernGate.Map.Dungeon
@:FieldEvent = WyvernGate.Event.Field
@:Location = WyvernGate.Map.Location
@:random = WyvernGate.Core.Random

return ::{
  Landmark.database.newEntry(
    data : {
      name : 'Shrine of Fire',
      id: 'thechosen:shrine-of-fire',
      legendName : 'Shrine',
      fieldID : 'thechosen:shrine-of-fire',
      symbol: 'M',
      blueprint : import(:'assets/maps/landmarks/shrine.json'),
      events : {
        
      }
    }
  );


  Landmark.database.newEntry(
    data : {
      name : 'Shrine of Ice',
      id: 'thechosen:shrine-of-ice',
      legendName : 'Shrine',
      fieldID : 'thechosen:shrine-of-ice',
      symbol: 'M',
      blueprint : import(:'assets/maps/landmarks/shrine.json'),
      events : {
        
      }
    }
  );


  Landmark.database.newEntry(
    data : {
      name : 'Shrine of Thunder',
      id: 'thechosen:shrine-of-thunder',
      legendName : 'Shrine',
      fieldID : 'thechosen:shrine-of-thunder',
      symbol: 'M',
      blueprint : import(:'assets/maps/landmarks/shrine.json'),
      events : {
        
      }
    }
  );

  Landmark.database.newEntry(
    data : {
      name : 'Shrine of Light',
      id: 'thechosen:shrine-of-light',
      legendName : 'Shrine',
      fieldID : 'thechosen:shrine-of-light',
      symbol: 'M',
      blueprint : import(:'assets/maps/landmarks/shrine.json'),
      events : {
        
      }
    }
  );

  Field.database.newEntry(
    data: {
      name: 'Shrine: Lost Floor',
      id: 'thechosen:shrine-lost-floor',
      symbol : 'M',
      traits : 
        Field.TRAIT.UNIQUE |
        Field.TRAIT.PEACEFUL |
        Field.TRAIT.EPHEMERAL |
        Field.TRAIT.POINT_OF_NO_RETURN,
        
      fieldEvents : random.Quota.create(),
        
      eventPreference : FieldEvent.KIND.PEACEFUL,

      objects : random.Quota.create(
        min : 5,
        max : 5,
        required : [
          {id: 'thechosen:final-stairs'},
          {id: 'base:small-chest'},
          {id: 'base:small-chest'},
          {id: 'base:small-chest'},
          {id: 'base:enchantment-stand'}
        ]
      ),
      fieldType : Field.TYPE.DUNGEON,
      mapHint:{},
      events : {
      
        onVisit ::(field, island) {
          @:canvas = import(module:'core/graphics/canvas.mt');
          @:windowEvent = import(module:'core/windowevent.mt');
          windowEvent.queueMessage(text:'It seems this area has been long forgotten...');
        }
      }        
    }
  ) 



  Field.database.newEntry(
    data: {
      name : 'Shrine of Fire',
      id : 'thechosen:shrine-of-fire',
      symbol:'M',
      
      objects : random.Quota.create(
        min : 3,
        max : 5,

        possible : [
          // the standard set
          {value:{id: 'base:fountain'}, rarity:18},
          {value:{id: 'base:potion-shop'}, rarity: 100},
          {value:{id: 'base:wyvern-statue'}, rarity: 15},
          {value:{id: 'base:enchantment-stand'}, rarity: 35},
          {value:{id: 'base:wyvern-statue'}, rarity: 50},


          {value:{id: 'base:healing-circle'}, rarity:30},


          {value:{id: 'base:clothing-shop'}, rarity: 100},
          {value:{id: 'base:fancy-shop'}, rarity: 500}

        ],
        required : [
          {id: 'thechosen:stairs-down'},
          {id: 'base:item'},
          {id: 'base:item'}
        ]
      ),
      
      fieldEvents : random.Quota.create(
        quotas : [0, 2, 1, 1, 2]
      ),
      
      fieldType : Field.TYPE.DUNGEON,
      traits : 
        Field.TRAIT.UNIQUE |
        Field.TRAIT.POINT_OF_NO_RETURN |
        Field.TRAIT.EPHEMERAL,

      eventPreference : FieldEvent.KIND.HOSTILE,


      mapHint:{
        layoutType: DungeonMap.LAYOUT_ALPHA
      },
      events : {
        onVisit ::(field, island) {
          if (field.floor == 0) {
            windowEvent.queueMessage(
              text:"This place seems to shift before you..."
            );
          }
        },
        
        onLoadContent ::(field) {
          if (field.floor == 0)
            field.digEntrance(
              linkedPortalID : 'landmark-portal'
            );
      
        }
      }
    }
  )

  Field.database.newEntry(
    data: {
      name : 'Shrine of Ice',
      id : 'thechosen:shrine-of-ice',
      symbol : 'M',
      fieldType : Field.TYPE.DUNGEON,
      traits : 
        Field.TRAIT.UNIQUE |
        Field.TRAIT.POINT_OF_NO_RETURN |
        Field.TRAIT.EPHEMERAL,
        
      objects : random.Quota.create(
        min: 5,
        max: 8,
        possible : [
    //          {id: 'Stairs Down', rarity:1},
          {value:{id: 'base:fountain'}, rarity:18},
          {value:{id: 'base:wyvern-statue'}, rarity: 45},
          {value:{id: 'base:small-chest'}, rarity: 36},
          {value:{id: 'base:locked-chest'}, rarity: 22},
          {value:{id: 'base:magic-chest'}, rarity: 40},
          {value:{id: 'base:healing-circle'}, rarity:20},

          {value:{id: 'base:potion-shop'}, rarity: 100},
          {value:{id: 'base:clothing-shop'}, rarity: 300},
          {value:{id: 'base:fancy-shop'}, rarity: 500},
        ],
        required : [
          {id: 'thechosen:stairs-down'},
          {id: 'base:item'},
          {id: 'base:item'},
          {id: 'base:enchantment-stand'}
          
        ]
      ),
      
      fieldEvents : random.Quota.create(
        quotas : [2, 4, 3, 4, 4],
        required : [
          'base:dungeon-encounters',
          'base:item-specter'
        ]
      ),

      eventPreference : FieldEvent.KIND.HOSTILE,

      mapHint:{
        layoutType: DungeonMap.LAYOUT_BETA
      },
      events : {
        onVisit ::(field, island) {
          if (field.floor == 0)
            windowEvent.queueMessage(
              text:"This place seems to shift before you..."
            );
        
        },

        onLoadContent ::(field) {
          if (field.floor == 0)
            field.digEntrance(
              linkedPortalID : 'landmark-portal'
            );

        }


      }
    }
  )

  Field.database.newEntry(
    data: {
      name : 'Shrine of Thunder',
      id : 'thechosen:shrine-of-thunder',
      symbol : 'M',
      fieldType : Field.TYPE.DUNGEON,
      traits : 
        Field.TRAIT.UNIQUE |
        Field.TRAIT.POINT_OF_NO_RETURN |
        Field.TRAIT.EPHEMERAL,

      objects : random.Quota.create(
        min : 6,
        max: 8,
        possible : [
    //          {id: 'Stairs Down', rarity:1},
          {value:{id: 'base:fountain'}, rarity:18},
          {value:{id: 'base:potion-shop'}, rarity: 17},
          {value:{id: 'base:wyvern-statue'}, rarity: 50},
          {value:{id: 'base:locked-chest'}, rarity: 40},
          {value:{id: 'base:magic-chest'}, rarity: 60},

          {value:{id: 'base:healing-circle'}, rarity:25},

          {value:{id: 'base:clothing-shop'}, rarity: 80},
          {value:{id: 'base:fancy-shop'}, rarity: 100},

          {value:{id: 'base:enchantment-stand'}, rarity: 10}
        ],
        required : [
          {id: 'thechosen:stairs-down'},
          {id: 'base:item'},
          {id: 'base:item'},

          {id: 'base:warp-point'},
        ]
      ),
      
      fieldEvents : random.Quota.create(
        quotas : [2, 5, 4, 3, 5],
        required : [
          'base:dungeon-encounters',
          'base:item-specter',
        ]
        
      ),


      eventPreference : FieldEvent.KIND.HOSTILE,


      mapHint:{
        layoutType: DungeonMap.LAYOUT_GAMMA
      },
      events : {
        onVisit ::(field, island) {
          if (field.floor == 0)
            windowEvent.queueMessage(
              text:"This place seems to shift before you..."
            );
        
        },


        onLoadContent ::(field) {
          if (field.floor == 0)
            field.digEntrance(
              linkedPortalID : 'landmark-portal'
            );
    
        }


      }
    }
  )


  Field.database.newEntry(
    data: {
      name : 'Shrine of Light',
      id : 'thechosen:shrine-of-light',
      symbol : 'M',
      
      objects : random.Quota.create(
        min : 6,
        max: 8,
        
        possible : [
    //          {id: 'Stairs Down', rarity:1},
          {value:{id: 'base:fountain'}, rarity:18},
          {value:{id: 'base:potion-shop'}, rarity: 17},
          {value:{id: 'base:wyvern-statue'}, rarity: 50},
          {value:{id: 'base:small-chest'}, rarity: 16},
          {value:{id: 'base:locked-chest'}, rarity: 40},
          {value:{id: 'base:magic-chest'}, rarity: 15},

          {value:{id: 'base:healing-circle'}, rarity:35},

          {value:{id: 'base:clothing-shop'}, rarity: 100},
          {value:{id: 'base:fancy-shop'}, rarity: 50},
          {value:{id: 'base:enchantment-stand'}, rarity:10}

        ],
        required : [
          {id: 'thechosen:stairs-down'},
          {id: 'base:small-chest'},
          
          {id: 'base:warp-point'},
          {id: 'base:warp-point'}          
        ]


      ),
      
      fieldEvents : random.Quota.create(
        quotas : [2, 5, 4, 3, 5],
        required : [
          'base:dungeon-encounters',
          'base:item-specter',
          'base:mimic'
        ]
      ),
      

      fieldType : Field.TYPE.DUNGEON,
      traits : 
        Field.TRAIT.UNIQUE |
        Field.TRAIT.POINT_OF_NO_RETURN |
        Field.TRAIT.EPHEMERAL,

      eventPreference : FieldEvent.KIND.HOSTILE,



      mapHint:{
        layoutType: DungeonMap.LAYOUT_DELTA
      },
      events : {
        onVisit ::(field, island) {
          if (field.floor == 0)
            windowEvent.queueMessage(
              text:"This place seems to shift before you..."
            );
        
        },

        onLoadContent ::(field) {
          if (field.floor == 0)
            field.digEntrance(
              linkedPortalID : 'landmark-portal'
            );
        }



      }
    }
  )



  Field.database.newEntry(
    data: {
      name : 'Fire Wyvern Dimension',
      id : 'thechosen:fire-wyvern-dimension',
      symbol : 'M',
      minObjects : 2,
      maxObjects : 2,
      traits : 
        Field.TRAIT.UNIQUE   |
        Field.TRAIT.PEACEFUL |
        Field.TRAIT.EPHEMERAL,

      eventCounts : [0],
      eventPreference : FieldEvent.KIND.PEACEFUL,
      fieldType : Field.TYPE.DUNGEON,

      objects : random.Quota.create(
        required : [
          {id: 'thechosen:throne-fire'},
          {id: 'base:revival-circle'}
        ]
      ),
      fieldEvents : random.Quota.create(),
      
      
      mapHint : {
        roomSize: 20,
        roomAreaSize: 15,
        roomAreaSizeLarge: 15,
        emptyAreaCount: 1,
        wallCharacter: ' '
        
      },
      events : {}        
    }
  )    



  Field.database.newEntry(
    data: {
      name : 'Ice Wyvern Dimension',
      id : 'thechosen:ice-wyvern-dimension',
      symbol : 'M',
      fieldType : Field.TYPE.DUNGEON,
      traits : 
        Field.TRAIT.UNIQUE   |
        Field.TRAIT.PEACEFUL |
        Field.TRAIT.EPHEMERAL,


      eventPreference : FieldEvent.KIND.PEACEFUL,

      objects : random.Quota.create(
        required : [
          {id: 'thechosen:throne-ice'},
          {id: 'base:revival-circle'}
        ]
      ),
      fieldEvents : random.Quota.create(),


      
      mapHint : {
        roomSize: 20,
        roomAreaSize: 15,
        roomAreaSizeLarge: 15,
        emptyAreaCount: 1,
        wallCharacter: ' '
        
      },
      events : {}
      
    }
  ) 

  Field.database.newEntry(
    data: {
      name : 'Thunder Wyvern Dimension',
      id : 'thechosen:thunder-wyvern-dimension',
      symbol : 'M',
      fieldType : Field.TYPE.DUNGEON,
      traits : 
        Field.TRAIT.UNIQUE   |
        Field.TRAIT.PEACEFUL |
        Field.TRAIT.EPHEMERAL,


      eventPreference : FieldEvent.KIND.PEACEFUL,

      objects : random.Quota.create(
        required : [
          {id: 'thechosen:throne-thunder'},
          {id: 'base:revival-circle'}
        ]
      ),
      fieldEvents : random.Quota.create(),

      
      mapHint : {
        roomSize: 20,
        roomAreaSize: 15,
        roomAreaSizeLarge: 15,
        emptyAreaCount: 1,
        wallCharacter: ' '
        
      },
      events : {}
    }
  ) 


  Field.database.newEntry(
    data: {
      name : 'Light Wyvern Dimension',
      id : 'thechosen:light-wyvern-dimension',
      symbol : 'M',
      fieldType : Field.TYPE.DUNGEON,
      traits : 
        Field.TRAIT.UNIQUE   |
        Field.TRAIT.PEACEFUL |
        Field.TRAIT.EPHEMERAL,

      objects : random.Quota.create(
        required : [
          {id: 'thechosen:throne-light'},
          {id: 'base:revival-circle'}
        ]
      ),
      fieldEvents : random.Quota.create(),

      eventPreference : FieldEvent.KIND.PEACEFUL,

      
      mapHint : {
        roomSize: 20,
        roomAreaSize: 15,
        roomAreaSizeLarge: 15,
        emptyAreaCount: 1,
        wallCharacter: ' '
        
      },
      events : {}
      
    }
  ) 
  


  /*
  Field.database.newEntry(
    data: {
      name : 'Dark Lair',
      id : 'thechosen:dark-lair',
      symbol : 'M',
      minObjects : 0,
      maxObjects : 4,

      traits : 
        Field.TRAIT.UNIQUE |
        Field.TRAIT.POINT_OF_NO_RETURN |
        Field.TRAIT.EPHEMERAL,

      eventCounts : [0, 2, 3, 4, 2, 3],

      eventPreference : FieldEvent.KIND.HOSTILE,


      fieldType : Field.TYPE.DUNGEON,
      requiredEvents : [
        'base:damned-souls',
      ],
      possibleObjects : [
  //          {id: 'Stairs Down', rarity:1},
        {id: 'base:fountain', rarity:18},
        {id: 'base:potion-shop', rarity: 17},
        {id: 'base:wyvern-statue', rarity: 15},
        {id: 'base:small-chest', rarity: 16},
        {id: 'base:locked-chest', rarity: 11},
        {id: 'base:magic-chest', rarity: 15},

        {id: 'base:Healing Circle', rarity:35}

      ],
      requiredObjects : [
        {id: 'base:enchantment-stand'},
        {id: 'base:stairs-up'},
        {id: 'base:locked-chest'},
        {id: 'base:Small-chest'}
      ],
      mapHint:{
        layoutType: DungeonMap.LAYOUT_EPSILON
      },
      events : {
        onVisit ::(field, island) {
          if (field.floor == 0)
            windowEvent.queueMessage(
              text:"This place seems to shift before you..."
            );
        }
      }
    }
  )

  
  Field.database.newEntry(
    data : {
      name : 'Dark Lair - Entrance',
      id : 'thechosen:dark-lair-entrance',
      symbol : '#',
      minObjects : 0,
      maxObjects : 0,
      traits : 
        Field.TRAIT.UNIQUE |
        Field.TRAIT.POINT_OF_NO_RETURN |
        Field.TRAIT.PEACEFUL,

      eventCounts : [0],
      eventPreference : FieldEvent.KIND.PEACEFUL,



      fieldType : Field.TYPE.CUSTOM,
      requiredEvents : [],
      possibleObjects : [
      ],
      requiredObjects : [
      ],
      mapHint : {
      },
      
      events : {
        onLoadContent ::(field, island){
          @:map = field.map;
          @:width = 100;
          @:height = 60;
          map.undefinedCharacter = '.'
          
          
          @:CASTLE_MAIN_X = 30;
          @:CASTLE_MAIN_HEIGHT = 13;
          @:CASTLE_MAIN_WIDTH = 32;
          @:CASTLE_WINDOW_HEIGHT = 3;
          
          @:CASTLE_EXT_HEIGHT = 18;

          @:PATH_HEIGHT = 22;



          // main castle
          map.paintScenerySolidRectangle(
            x: CASTLE_MAIN_X,
            y: 0,
            width: CASTLE_MAIN_WIDTH,
            height: CASTLE_MAIN_HEIGHT,
            symbol : map.addScenerySymbol(
              character: '▓'
            ),
            isWall:true
          );
          
          map.paintScenerySolidRectangle(
            x: 0,
            y: 0,
            width: CASTLE_MAIN_X,
            height: CASTLE_EXT_HEIGHT,
            symbol : map.addScenerySymbol(
              character: '▓'
            ),
            isWall:true
          );
          
          map.paintScenerySolidRectangle(
            x: CASTLE_MAIN_X + CASTLE_MAIN_WIDTH,
            y: 0,
            width: width - (CASTLE_MAIN_X + CASTLE_MAIN_WIDTH)-1,
            height: CASTLE_EXT_HEIGHT,
            symbol : map.addScenerySymbol(
              character: '▓'
            ),
            isWall:true
          );
          

          map.paintScenerySolidRectangle(
            x: CASTLE_MAIN_X + CASTLE_MAIN_WIDTH/2 - 2,
            y: CASTLE_MAIN_HEIGHT - 1,
            width: 4,
            height: 1,
            symbol : map.addScenerySymbol(
              character: ' '
            ),
            isWall:false
          );
          
          @:l = field.addLocation(
            location: Location.new(
              field: field,
              base:Location.database.find(id: 'thechosen:foreboding-entrance'),
              x: CASTLE_MAIN_X + CASTLE_MAIN_WIDTH/2 - 2,
              y: CASTLE_MAIN_HEIGHT - 1
            ),
            width: 4,
            height: 1
          );


          // castle details 
          // grows down
          @:makeWindow ::<= {
            @:emp = map.addScenerySymbol(character: ' ');
            return ::(x, y) {
              map.paintScenerySolidRectangle(
                x,
                y,
                width: 1,
                height: CASTLE_WINDOW_HEIGHT,
                symbol: emp,
                isWall : false
              );
            }
          }

          @:makeWindowPair::(x, y) {
            makeWindow(x, y);
            makeWindow(x:x+2, y);
          }





          for(0, 2) ::(y) {

            for(0, 2) ::(i) {          
              makeWindowPair(
                x: CASTLE_MAIN_X + 1 + i * 5, 
                y: CASTLE_MAIN_HEIGHT - CASTLE_WINDOW_HEIGHT - 2 - y*(CASTLE_WINDOW_HEIGHT + 2));
            }

            for(0, 2) ::(i) {          
              makeWindowPair(
                x: CASTLE_MAIN_X + CASTLE_MAIN_WIDTH - 4 - i * 5, 
                y: CASTLE_MAIN_HEIGHT - CASTLE_WINDOW_HEIGHT - 2 - y*(CASTLE_WINDOW_HEIGHT + 2));
            }
          }


          for(0, 3) ::(y) {
            for(0, 5) ::(i) {          
              makeWindowPair(
                x: CASTLE_MAIN_X - (1 + 4 + i * 5), 
                y: CASTLE_EXT_HEIGHT - CASTLE_WINDOW_HEIGHT - 2 - y*(CASTLE_WINDOW_HEIGHT + 2) + 1);
            }

            for(0, 5) ::(i) {          
              makeWindowPair(
                x: CASTLE_MAIN_X + CASTLE_MAIN_WIDTH + (2 + i * 5), 
                y: CASTLE_EXT_HEIGHT - CASTLE_WINDOW_HEIGHT - 2 - y*(CASTLE_WINDOW_HEIGHT + 2) + 1);
            }
          }







          // pathway 

          map.paintScenerySolidRectangle(
            x: 0,
            y: CASTLE_EXT_HEIGHT,
            width: CASTLE_MAIN_X+CASTLE_MAIN_WIDTH/2-2,
            height: PATH_HEIGHT,
            symbol : map.addScenerySymbol(
              character: '.'
            ),
            isWall:true
          );

          map.paintScenerySolidRectangle(
            x: CASTLE_MAIN_X+CASTLE_MAIN_WIDTH/2+2,
            y: CASTLE_EXT_HEIGHT,
            width: width - CASTLE_MAIN_X+CASTLE_MAIN_WIDTH/2-1,
            height: PATH_HEIGHT,
            symbol : map.addScenerySymbol(
              character: '.'
            ),
            isWall:true
          );


          map.paintScenerySolidRectangle(
            x: 0,
            y: CASTLE_EXT_HEIGHT + PATH_HEIGHT,
            width: width-1,
            height: height - (CASTLE_EXT_HEIGHT + PATH_HEIGHT) - 1,
            symbol : map.addScenerySymbol(
              character: '.'
            ),
            isWall:true
          );
          

          map.paintScenerySolidRectangle(
            x: CASTLE_MAIN_X + CASTLE_MAIN_WIDTH/2 - 5,
            y: CASTLE_EXT_HEIGHT + PATH_HEIGHT - 3,
            width: 10,
            height: 6,
            symbol : map.addScenerySymbol(
              character: ' '
            ),
            isWall:false
          );





            



          map.setPointer(
            x: CASTLE_MAIN_X + CASTLE_MAIN_WIDTH / 2,
            y: CASTLE_EXT_HEIGHT + PATH_HEIGHT
          );
          
          map.paged = false;

        
        },
      }
    }
  );  
  */
  
}
