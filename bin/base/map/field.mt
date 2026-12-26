/*
  Wyvern Gate, a procedural, console-based RPG
  Copyright (C) 2023, Johnathan Corkery (jcorkery@umich.edu)

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see <https://www.gnu.org/licenses/>.
*/
@:class = import(module:'Matte.Core.Class');
@:databaseItemMutatorClass = import(module:'core/data/databaseitemmutatorclass.mt');
@:Database = import(module:'core/data/database.mt');
@:State = import(module:'core/data/state.mt');
@:sound = import(module:'core/sound.mt');
@:random = import(module:'core/random.mt');


@:StateType = State.create(
  items : {
    floorHint : 0,
    base : empty,
    isSparse : true  
  }
);


@:TYPE = {
  // Dungeon mode features a generation algorithm to determine areas and 
  // points of interest in a continuous, connected space.
  // Objects are placed within these map areas calculated.
  // In dungeon mode, every object (required / possible) is a location specification
  /*
      {
        // the ID of the location to spawn
        id: 'location-id',
        
        // optional symbol to override its mark with 
        overrideSymbol : '*',
        
        // Optional override name
        overrideName : 'My Display Name',
      
        // Optional any-data to pass to the location.
        data : {
          someData : thing
        },
        
        // Optional relative rarity (higher means more rare)
        // Only used for "possible" entries
        rarity : 10
      }
  */
  DUNGEON : {},
  
  // In structure mode, every object (required / possible) is a portal.
  // "buildings" are created with portals leading to the objects.
  // This is purely cosmetic and used for placement.
  // Portals are special jump points to other fields.
  // Technically, portals are special locations within the fields.
  /*
      {
        // the ID of a field to warp to.
        // Fields created this way are generated on-the-fly 
        // upon first visiting the portal. The field is 
        // also added to a 
        id: 'field-id',
        
        // optional symbol to identify the structure associated with the portal
        // More often than not override symbols are blank
        symbol : '*',
        
        // Public name of the portal to show.
        name : 'Shop',
      
        // Optional any-data to pass to the field 
        data : {
          someData : thing
        },
        
        // Optional relative rarity (higher means more rare)
        // Only used for "possible" entries
        rarity : 10
      }
  */
  STRUCTURE : {},
  
  // objects are ignored and it is up to the field or manager 
  // to populate the field.
  CUSTOM : {},
  
  // imports a json layout in "single" mode, where 
  // a random pattern is loaded as a valid map.
  // NOTE: all json files are preloaded by the 
  // game at startup or on modload
  //
  // Each blueprint interprets objects as 
  // locations.
  BLUEPRINT_SINGLE ::(path) <-
    {
      blueprint : true,
      single : true,
      data : import(:path)
    },
    
  // Each blueprint interprets objects as 
  // locations.
  BLUEPRINT_COLLAGE ::(path) <-
    {
      blueprint : true,
      single : false,
      data : import(:path)
    }
}

@:TRAIT = {
  NONE : 0,
  UNIQUE : 1,
  PEACEFUL : 2,
  DUNGEON_FORCE_ENTRANCE: 4,
  EPHEMERAL: 8,
  CAN_SAVE : 16,
  POINT_OF_NO_RETURN : 32,
  GUARDED : 64,
  NOTHING_HIDDEN : 128,
  
  // by default, locations are of structure size small 
  // this bumps it up. really only for structure maps
  STRUCTURE_LARGE : 256,
  
  STRUCTURE_RESIDENTIAL : 512,
  STRUCTURE_BUSINESS : 1024,
  STRUCTURE_UTILITY : 2048

}


@:reset ::{

@:DungeonMap = import(module:'base/map/dungeon.mt');
@:windowEvent = import(module:'core/windowevent.mt');
@:FieldEvent = import(module:'base/event/field.mt');

Field.database.newEntry(
  data: {
    name: 'MidmapField',
    id: 'base:midmap-field',
    symbol : ' ',
    
    objects : random.Quota.create(),
    fieldEvents : random.Quota.create(),
    eventPreference : FieldEvent.KIND.HOSTILE,
    fieldType : TYPE.CUSTOM,
    traits : 
      TRAIT.CAN_SAVE,
    mapHint : {
      roomSize: 20
    },
    events :{

    }
  }
)



Field.database.newEntry(
  data: {
    name: 'Town',
    id: 'base:town',
    symbol : '#',
    
    objects : random.Quota.create(
      min : 7,
      max : 15,
      possible : [
        {
          value:{
            name : 'Home',
            symbol: ' ',
            id:'base:home-inside'
          },
          rarity:20
        },

        {
          value: {
            name : 'Tavern',
            symbol: '&',
            id: 'base:tavern-inside'
          },
          
          rarity: 50,
          onlyOne : true
        },
        {
          value: {
            name : 'Blacksmith',
            symbol: '/',
            id: 'base:blacksmith-inside'
          },
          
          rarity: 80,
          onlyOne : true
        }
      ],
      required : [
        {
          name : 'Shop',
          symbol: '$',
          id: 'base:shop-inside'
        }


        /*    
        {id:'base:arts-tecker'},
        {id:'base:school'},
        {id:'base:tavern'},
        {id:'base:blacksmith'},
        {id:'base:inn'}      
        */
      ]
    ),
    
    fieldEvents : random.Quota.create(
      //quotas : [0, 1, 2, 3]
    ),
    
    eventPreference : FieldEvent.KIND.PEACEFUL,
    fieldType : TYPE.STRUCTURE,
    traits : 
      TRAIT.GUARDED |
      TRAIT.CAN_SAVE |
      TRAIT.PEACEFUL,


    mapHint : {
      roomSize: 30,
      roomAreaSize: 7,
      roomAreaSizeLarge: 9,
      emptyAreaCount: 6,
      wallCharacter: '!',
      scatterChar: 'Y',
      scatterRate: 0.3
    },
    events :{
      onVisit ::(field, island) {
        sound.playBGM(name:'town-2', loop:true);
      }
    }
  }
)



Field.database.newEntry(
  data: {
    name: 'Home Town',
    id: 'base:town-start',
    symbol : '#',
    
    objects : random.Quota.create(
      min : 4,
      max : 6,
      possible : [
        {
          value: {
            name : 'Home',
            symbol: ' ',
            id:'base:home-inside'
          }, 
          rarity:20
        }
        //{id:'guild', rarity: 25}
      ],
      required : [
        {
          name : 'Your Home',
          symbol: ' ',
          id:'base:home-inside-start', rarity:20
        },

        {
          name : 'Shop',
          symbol: '$',
          id: 'base:shop-inside'
        },


        {
          name : 'Tavern',
          symbol: '&',
          id: 'base:tavern-inside'
        },
        {
          name : 'Blacksmith',
          symbol: '/',
          id: 'base:blacksmith-inside'
        }


        /*    
        {id:'base:arts-tecker'},
        {id:'base:school'},
        {id:'base:tavern'},
        {id:'base:blacksmith'},
        {id:'base:inn'}      
        */
      ]


    ),
    
    
    fieldEvents : random.Quota.create(),
    eventPreference : FieldEvent.KIND.PEACEFUL,
    fieldType : TYPE.STRUCTURE,
    traits : 
      TRAIT.GUARDED |
      TRAIT.CAN_SAVE |
      TRAIT.PEACEFUL,

    mapHint : {
      roomSize: 30,
      roomAreaSize: 7,
      roomAreaSizeLarge: 9,
      emptyAreaCount: 6,
      wallCharacter: '!',
      scatterChar: 'Y',
      scatterRate: 0.3
    },
    events :{
      onVisit ::(field, island) {
        sound.playBGM(name:'town-2', loop:true);
      }
    }
  }
)



Field.database.newEntry(
  data: {
    name: '',
    id: 'base:none',
    symbol : ' ',
    objects : random.Quota.create(),
    fieldEvents : random.Quota.create(),
    eventPreference : FieldEvent.KIND.PEACEFUL,
    fieldType : TYPE.STRUCTURE,
    traits : 
      TRAIT.GUARDED |
      TRAIT.CAN_SAVE |
      TRAIT.PEACEFUL | 
      TRAIT.UNIQUE,

    mapHint : {
      roomSize: 30,
      roomAreaSize: 7,
      roomAreaSizeLarge: 9,
      emptyAreaCount: 6,
      wallCharacter: '!',
      scatterChar: 'Y',
      scatterRate: 0.3
    },
    events : {}
  }
)



Field.database.newEntry(
  data: {
    name: 'City',
    id: 'base:city',
    symbol : '|',
    objects : random.Quota.create(
      min : 12,
      max : 17,
      possible : [
        {
          value: {
            name : 'Home',
            symbol: ' ',
            id:'base:home-inside', 
          },
          rarity:20
        }
        //{id:'inn', rarity: 3},
        //{id:'guild', rarity: 25}
        //{id:'tavern', rarity: 100}
        //{id:'school', rarity: 7}
      ],
      required: [
        {
          name : 'Shop',
          symbol: '$',
          id: 'base:shop-inside'
        },
        {
          name : 'Shop',
          symbol: '$',
          id: 'base:shop-inside'
        },
        {
          name : 'Shop',
          symbol: '$',
          id: 'base:shop-inside'
        },            
        {
          name : 'Tavern',
          symbol: '&',
          id: 'base:tavern-inside'
        },
        {
          name : 'Blacksmith',
          symbol: '/',
          id: 'base:blacksmith-inside'
        }



        /*
        'base:auction-house',
        'base:arts-tecker',
        'base:tavern',
        'base:arena',
        'base:inn',
        'base:school',
        'base:school',
        'base:blacksmith'      
        */
      ]
    ),
    fieldEvents : random.Quota.create(),
    traits : 
      TRAIT.PEACEFUL |
      TRAIT.GUARDED |
      TRAIT.CAN_SAVE,
    eventPreference : FieldEvent.KIND.PEACEFUL,

    fieldType : TYPE.STRUCTURE,

    mapHint : {
      roomSize: 30,
      roomAreaSize: 5,
      roomAreaSizeLarge: 7,
      emptyAreaCount: 18,
      wallCharacter : '|'
    },
    events : {
      onVisit ::(field, island) {
        sound.playBGM(name:'town-2', loop:true);
      }
    }    
  }
)


Field.database.newEntry(
  data: {
    name: 'Mine',
    id: 'base:mine',
    symbol : 'O',
    
    objects : random.Quota.create(
      min : 10,
      max : 15,
      possible : [
        {value:{id:'base:ore-vein'}, rarity: 1},
      ],
      required : [
        {id:'base:ore-vein'},
        {id:'base:smelter'},
      ]

    ),
    
    fieldEvents : random.Quota.create(),
    eventPreference : FieldEvent.KIND.HOSTILE,

    traits : 
      TRAIT.PEACEFUL |
      TRAIT.CAN_SAVE,

    fieldType : TYPE.DUNGEON,
    mapHint : {
      roomSize: 15,
      roomAreaSize: 5,
      roomAreaSizeLarge: 10,
      emptyAreaCount: 15
    },
    events : {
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
    name: 'Cave',
    id: 'base:cave-start',
    symbol : 'A',
    objects : random.Quota.create(
      min : 3,
      max : 6,
      possible : [
        {value:{id:'base:item'}, rarity: 1},
      ],
      required : [
        {id:'base:item'},
        {id:'base:cave-hole'}
      ]
    ),
    fieldEvents : random.Quota.create(),
    eventPreference : FieldEvent.KIND.HOSTILE,

    traits : 0,

    fieldType : TYPE.DUNGEON,
    
    mapHint : {
      roomSize: 35,
      roomAreaSize: 5,
      roomAreaSizeLarge: 10,
      emptyAreaCount: 15
    },
    events : {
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
    name: 'Cave',
    id: 'base:cave',
    symbol : 'A',
    objects : random.Quota.create(
      min : 2,
      max : 5,
      possible : [
        {value:{id:'base:item'}, rarity: 1},
      ],
      required : [
        {id:'base:item'},
        {id:'base:cave-hole'},

      ]
    ),
    
    fieldEvents : random.Quota.create(
      quotas : [1, 1, 1, 2],
      required : [
        'base:creature-encounters',
      ],
      possible : [
        {value:'base:dungeon-encounters', rarity: 1}
      ]
    ),
    eventPreference : FieldEvent.KIND.HOSTILE,

    traits : TRAIT.EPHEMERAL,

    fieldType : TYPE.DUNGEON,
    mapHint : {
      roomSize: 35,
      roomAreaSize: 5,
      roomAreaSizeLarge: 10,
      emptyAreaCount: 15
    },
    events : {}
    
  }
)


Field.database.newEntry(
  data: {
    name: 'Wyvern Gate',
    id: 'base:wyvern-gate',
    symbol : '@',
    
    objects : random.Quota.create(
      required : [
        {id:'base:gate'}
      ]
    ),
    
    fieldEvents : random.Quota.create(),
    eventPreference : FieldEvent.KIND.PEACEFUL,

    traits : 
      TRAIT.UNIQUE |
      TRAIT.PEACEFUL |
      TRAIT.CAN_SAVE,

    fieldType : TYPE.DUNGEON,
    
    mapHint : {
      roomSize: 25,
      wallCharacter: 'Y',
      roomAreaSize: 5,
      roomAreaSizeLarge: 7,
      emptyAreaCount: 30
    },
    events : {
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
    name: 'Mysterious Shrine',
    id: 'base:mysterious-shrine',
    symbol : 'M',
    
    objects : random.Quota.create(
      min : 6,
      max : 10,
      required : [
        {id:'base:stairs-down'},
        {id:'base:stairs-down'},
        {id:'base:enchantment-stand'},
        {id:'base:item'},
        {id:'base:item'},
        {id:'base:warp-point'},
      ],
      possible : [
        {value:{id: 'base:fountain'}, rarity:18},
        {value:{id: 'base:potion-shop'}, rarity: 25},
        {value:{id: 'base:wyvern-statue'}, rarity: 50},
        {value:{id: 'base:small-chest'}, rarity: 30},
        {value:{id: 'base:locked-chest'}, rarity: 40},
        {value:{id: 'base:magic-chest'}, rarity: 15},

        {value:{id: 'base:healing-circle'}, rarity:35},

        {value:{id: 'base:clothing-shop'}, rarity: 100},
        {value:{id: 'base:fancy-shop'}, rarity: 50}
      ]
    ),
    
    fieldEvents : random.Quota.create(
      quotas : [1, 2, 3, 4]
    ),
    
    traits : 
      TRAIT.UNIQUE |
      TRAIT.POINT_OF_NO_RETURN |
      TRAIT.EPHEMERAL,
    eventPreference : FieldEvent.KIND.HOSTILE,

    fieldType : TYPE.DUNGEON,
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
  data: {
    name: 'Lost Shrine',
    id: 'base:lost-shrine',
    symbol : 'M',
    objects : random.Quota.create(
      min: 4,
      max: 6,
      possible : [
  //          {id: 'Stairs Down', rarity:1},
        {value:{id: 'base:fountain'}, rarity:18},
        {value:{id: 'base:potion-shop'}, rarity: 25},
        {value:{id: 'base:wyvern-statue'}, rarity: 60},
        {value:{id: 'base:locked-chest'}, rarity: 40},
        {value:{id: 'base:locked-chest'}, rarity: 40},
        {value:{id: 'base:magic-chest'}, rarity: 50},
        {value:{id: 'base:enchantment-stand'}, rarity: 15},

        {value:{id: 'base:healing-circle'}, rarity:35},

        {value:{id: 'base:clothing-shop'}, rarity: 100},
        {value:{id: 'base:fancy-shop'}, rarity: 50}

      ],
      required : [
        {id: 'base:stairs-down'},
        {id: 'base:item'},
        {id: 'base:item'},
        {id: 'base:warp-point'}
      ]
    ),
    
    fieldEvents : random.Quota.create(
      quotas : [0, 1, 2, 3, 6]
    ),    
    
    traits :
      TRAIT.UNIQUE |
      TRAIT.POINT_OF_NO_RETURN |
      TRAIT.EPHEMERAL,

    eventPreference : FieldEvent.KIND.HOSTILE,

    fieldType : TYPE.DUNGEON,

    mapHint:{
      layoutType: DungeonMap.LAYOUT_DELTA
    },
    events : {
      onVisit ::(field, island) {
        when (field.data.isCompleted == true) ::<= {
          windowEvent.queueMessage(text:'The entrance looks to be covered in rubble. There\'s no way to enter it again.');
          return false;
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
    name: 'Shrine: Lost Floor',
    id: 'base:shrine-lost-floor',
    symbol : 'M',
    
    objects : random.Quota.create(
      required : [
        {id: 'base:treasure-pit'},
        {id: 'base:small-chest'},
        {id: 'base:small-chest'},
        {id: 'base:small-chest'},
        {id: 'base:small-chest'},
        {id: 'base:enchantment-stand'}
      ]

    ),
    fieldEvents : random.Quota.create(),
    eventPreference : FieldEvent.KIND.PEACEFUL,

    traits : 
      TRAIT.UNIQUE |
      TRAIT.PEACEFUL |
      TRAIT.POINT_OF_NO_RETURN |
      TRAIT.EPHEMERAL,

    fieldType : TYPE.DUNGEON,
    mapHint:{},
    events : {
      onVisit ::(field, island) {
        @:canvas = import(module:'core/graphics/canvas.mt');
        @:windowEvent = import(module:'core/windowevent.mt');
        windowEvent.queueMessage(text:'It seems this area has been long forgotten...', renderable:{render::<-canvas.fill()});
      }
    }    
  }
)


Field.database.newEntry(
  data: {
    name: 'Cave: End',
    id: 'base:cave-last-floor',
    symbol : 'A',
    
    objects : random.Quota.create(
      required : [
        {id: 'base:small-chest-plus'},
        {id: 'base:small-chest-plus'},
        {id: 'base:enchantment-stand'},
        {id: 'base:revival-circle'},
        {id: 'base:ladder'},
      ]
    ),
    
    fieldEvents : random.Quota.create(),
    

    eventPreference : FieldEvent.KIND.PEACEFUL,

    traits : 
      TRAIT.UNIQUE |
      TRAIT.PEACEFUL |
      TRAIT.POINT_OF_NO_RETURN,

    fieldType : TYPE.DUNGEON,
    mapHint : {
      roomSize: 15,
      roomAreaSize: 5,
      roomAreaSizeLarge: 9,
      emptyAreaCount: 6
    },
    events : {
      onVisit ::(field, island) {
        @:canvas = import(module:'core/graphics/canvas.mt');
        @:windowEvent = import(module:'core/windowevent.mt');
        windowEvent.queueMessage(text:'This seems to be the end of the cave...', renderable:{render::<-canvas.fill()});
      }
    }    
  }
)


Field.database.newEntry(
  data: {
    name: 'Treasure Room',
    id: 'base:treasure-room',
    symbol : 'O',
    traits : 
      TRAIT.UNIQUE |
      TRAIT.PEACEFUL,
      
    objects : random.Quota.create(
      min: 4,
      max: 9,
      possible : [
        {value:{id: 'base:small-chest'}, rarity:5},
      ],
      required : [
        {id: 'base:large-chest'},
        {id: 'base:ladder'},
        {id: 'base:revival-circle'}
      ]
    
    ),
    
    fieldEvents : random.Quota.create(),
    eventPreference : FieldEvent.KIND.PEACEFUL,
    fieldType : TYPE.DUNGEON,
    
    mapHint : {
      roomSize: 15,
      roomAreaSize: 7,
      roomAreaSizeLarge: 9,
      emptyAreaCount: 2
    },
    events : {
      onVisit ::(field, island) {
        @:world = import(module:'base/world.mt');
        windowEvent.queueMessage(text:'The party enters the pit full of treasure.');
        foreach(world.island.fields) ::(k, v) {
          v.data.isCompleted = true;
        }
      }
    }    
  }
)



Field.database.newEntry(
  data: {
    name: 'Village',
    id: 'base:village',
    symbol : '*',
    minObjects : 3,
    maxObjects : 7,
    fieldType : TYPE.STRUCTURE,
    traits :
      TRAIT.PEACEFUL |
      TRAIT.CAN_SAVE,
    eventPreference : FieldEvent.KIND.PEACEFUL,
      
    objects : random.Quota.create(
      min: 3,
      max : 7,
      required : [
        {
          name : 'Home',
          symbol: ' ',
          id:'base:home-inside'
        },
        {
          name : 'Tavern',
          symbol: '&',
          id: 'base:tavern-inside'
        },
      ],
      
      possible : [
        {value:{
            name : 'Home',
            symbol: ' ',
            id:'base:home-inside'
          }, rarity:1
        },
      ]
    ),
    
    fieldEvents : random.Quota.create(),
      
    mapHint : {
      roomSize: 25,
      roomAreaSize: 7,
      wallCharacter: '\'',
      roomAreaSizeLarge: 14,
      emptyAreaCount: 4
    },    
    events : {}
  }
)

Field.database.newEntry(
  data: {
    name: 'Villa',
    id: 'base:villa',
    symbol : '=',
    fieldType : TYPE.STRUCTURE,
    traits :
      TRAIT.PEACEFUL |
      TRAIT.CAN_SAVE,
    eventPreference : FieldEvent.KIND.PEACEFUL,

      
    objects : random.Quota.create(
      min: 3,
      max : 7,
      required : [
        {
          name : 'Home',
          symbol: ' ',
          id:'base:home-inside'
        },
        {
          name : 'Tavern',
          symbol: '&',
          id: 'base:tavern-inside'
        },
      ],
      
      possible : [
        {value:{
            name : 'Home',
            symbol: ' ',
            id:'base:home-inside'
          }, rarity:1
        },
      ]
    ),
    
    fieldEvents : random.Quota.create(),
    mapHint : {
      roomSize: 25,
      wallCharacter: ',',
      roomAreaSize: 7,
      roomAreaSizeLarge: 14,
      emptyAreaCount: 4
    },
    events : {}
  }
)

/*Field.database.newEntry(
  data: {
    id: 'Outpost',
    symbol : '[]',
    rarity : 500,        
    minObjects : 0,
    maxObjects : 0,
    possibleObjects : [
      //'barracks'        
    ],
    requiredObjects : []
  }
)*/

Field.database.newEntry(
  data: {
    name: 'Forest Cave',
    id: 'base:forest-cave',
    symbol : 'T',
    peaceful: true,
    fieldType : TYPE.DUNGEON,

    traits :
      TRAIT.EPHEMERAL |
      TRAIT.DUNGEON_FORCE_ENTRANCE,
    eventCounts : [0, 1],
    eventPreference : FieldEvent.KIND.HOSTILE,

    objects : random.Quota.create(
      min: 4,
      max: 6,
    
      required: [
        {id: 'base:item'},
        {id: 'base:item'},
        {id: 'base:item'},
        {id: 'base:item'},
        {id: 'base:item'},
        {id: 'base:item'}
      ],
      
      possible : [
        {value:{id: 'base:small-chest'}, rarity:1},      
      ]
    ),

    fieldEvents : random.Quota.create(
      min : 1,
      max : 1,
      required : [
        'base:the-snakesiren'      
      ]
    ),

    mapHint: {
      roomSize: 60,
      wallCharacter: 'Y',
      roomAreaSize: 7,
      roomAreaSizeLarge: 14,
      emptyAreaCount: 25,
      undefinedCharacter: '~'
    },
    events : {
      onVisit ::(field, island) {
        windowEvent.queueMessage(
          text:"This place seems to shift before you..."
        );    
      }
    }    
  }
)

Field.database.newEntry(
  data: {
    name: 'Hidden Forest Cave',
    id: 'base:forest-item-generic',
    symbol : 'T',
    peaceful: true,
    fieldType : TYPE.DUNGEON,

    traits :
      TRAIT.DUNGEON_FORCE_ENTRANCE,
    eventPreference : FieldEvent.KIND.HOSTILE,

    objects : random.Quota.create(
      min : 0,
      max : 2,
      possible : [
        {value:{id: 'base:small-chest'}, rarity:1},
      ]
    ),
    
    fieldEvents : random.Quota.create(
      min: 0,
      max : 1
    ),
    mapHint: {
      roomSize: 60,
      wallCharacter: 'Y',
      roomAreaSize: 7,
      roomAreaSizeLarge: 14,
      emptyAreaCount: 25,
      undefinedCharacter: '~'
    },
    events : {
      onVisit ::(field, island) {
        windowEvent.queueMessage(
          text:"This place seems to shift before you..."
        );    
      }
    }    
  }
)


Field.database.newEntry(
  data: {
    name: 'Hidden Forest Cave',
    id: 'base:forest-generic',
    symbol : 'T',
    peaceful: true,
    fieldType : TYPE.DUNGEON,

    traits :
      TRAIT.EPHEMERAL | 
      TRAIT.DUNGEON_FORCE_ENTRANCE,
      
    eventPreference : FieldEvent.KIND.HOSTILE,


    objects : random.Quota.create(
      min : 0,
      max : 2,
      possible : [
        {value:{id: 'base:small-chest'}, rarity:1},
      ]
    ),
    
    fieldEvents : random.Quota.create(
      min: 0,
      max : 1
    ),

    mapHint: {
      roomSize: 60,
      wallCharacter: 'Y',
      roomAreaSize: 7,
      roomAreaSizeLarge: 14,
      emptyAreaCount: 25,
      undefinedCharacter: '~'
    },
    events : {
      onVisit ::(field, island) {
        windowEvent.queueMessage(
          text:"This place seems to shift before you..."
        );    
      }
    }    
  }
)


Field.database.newEntry(
  data: {
    name: 'Shop: Inside',
    id: 'base:shop-inside',
    symbol : '$',
    fieldType : TYPE.BLUEPRINT_SINGLE(:'assets/maps/roomtest.json'),

    traits :
      TRAIT.PEACEFUL |
      TRAIT.UNIQUE |
      TRAIT.CAN_SAVE |
      TRAIT.NOTHING_HIDDEN |
      TRAIT.STRUCTURE_BUSINESS,
    eventPreference : FieldEvent.KIND.PEACEFUL,
    objects : random.Quota.create(),
    fieldEvents : random.Quota.create(),
    
    mapHint: {
    },
    events : {
    }
    
  }
)

Field.database.newEntry(
  data: {
    name: 'Blacksmith: Inside',
    id: 'base:blacksmith-inside',
    symbol : '/',
    fieldType : TYPE.BLUEPRINT_SINGLE(:'assets/maps/blacksmith.json'),

    traits :
      TRAIT.PEACEFUL |
      TRAIT.UNIQUE |
      TRAIT.CAN_SAVE |
      TRAIT.NOTHING_HIDDEN |
      TRAIT.STRUCTURE_BUSINESS,
    eventPreference : FieldEvent.KIND.PEACEFUL,

    objects : random.Quota.create(),
    fieldEvents : random.Quota.create(),

    mapHint: {
    },
    events : {
    }
    
  }
)

Field.database.newEntry(
  data: {
    name: 'Tavern: Inside',
    id: 'base:tavern-inside',
    symbol : '&',
    fieldType : TYPE.BLUEPRINT_SINGLE(:'assets/maps/tavern.json'),

    traits :
      TRAIT.PEACEFUL |
      TRAIT.UNIQUE |
      TRAIT.CAN_SAVE |
      TRAIT.NOTHING_HIDDEN |
      TRAIT.STRUCTURE_BUSINESS,

    eventPreference : FieldEvent.KIND.PEACEFUL,
    objects : random.Quota.create(),
    fieldEvents : random.Quota.create(),

    mapHint: {
    },
    events : {
    }
    
  }
)


Field.database.newEntry(
  data: {
    name: 'Home: Inside',
    id: 'base:home-inside',
    symbol : '',
    fieldType : TYPE.BLUEPRINT_SINGLE(:'assets/maps/home.json'),

    traits :
      TRAIT.PEACEFUL |
      TRAIT.UNIQUE |
      TRAIT.CAN_SAVE |
      TRAIT.NOTHING_HIDDEN |
      TRAIT.STRUCTURE_RESIDENTIAL,

    eventPreference : FieldEvent.KIND.PEACEFUL,

    objects : random.Quota.create(),
    fieldEvents : random.Quota.create(),


    mapHint: {
    },
    events : {
      onLeave::(field) {
        @:name = ::? {
          foreach(field.locations) ::(k, loc) {
            if (loc.base.id == 'base:person-static')
              send(:loc.name);
          }
        }
        when(name == empty) empty;
      
        foreach(field.locations) ::(k, loc) {
          when (loc.hasPortal) ::<= {
            @:location = field.island.findLocation(:loc.portal.destinationWorldID);
            @:targetLocation = location.field.getLocationPositions(:location)[0];
            
            @:items = location.field.map.itemsAt(x:targetLocation.x, y:targetLocation.y);
            when(items == empty) empty;
            
            foreach(items) ::(k, item) {
              @:location = item.data;
              when(location.base.id != 'base:sign') empty;
              location.name = name + '\'s Home';
              targetLocation.name = name;
            }
          }
        }
      }
    }
    
  }
)


Field.database.newEntry(
  data: {
    name: 'Home: Inside',
    id: 'base:home-inside-start',
    symbol : '',
    fieldType : TYPE.BLUEPRINT_SINGLE(:'assets/maps/home-chosen.json'),

    traits :
      TRAIT.PEACEFUL |
      TRAIT.UNIQUE |
      TRAIT.CAN_SAVE |
      TRAIT.NOTHING_HIDDEN |
      TRAIT.STRUCTURE_RESIDENTIAL,

    eventPreference : FieldEvent.KIND.PEACEFUL,

    objects : random.Quota.create(),
    fieldEvents : random.Quota.create(),
    mapHint: {
    },
    events : {
      onLoadContent::(field) {

      }
    }
    
  }
)
/*
Field.database.newEntry(
  data: {
    name: 'Cave',
    legendName: 'Cave',
    symbol : 'O',
    rarity : 200,        
    peaceful: true,
    isUnique : false,
    fieldType : TYPE.DUNGEON,
    pointOfNoReturn : false,
    ephemeral : false,
    dungeonForceEntrance: true,
    minObjects : 0,
    maxObjects : 0,
    guarded : false,
    canSave : true,
    requiredEvents : [
    ],
    possibleObjects : [],
    requiredObjects : [],
    mapHint: {},
    onCreate ::(field, island){},
    onVisit ::(field, island) {}
    
  }
)

Field.database.newEntry(
  data: {
    id: 'Abandoned Castle',
    legendName: 'Castle',
    symbol : 'X',
    rarity : 10000,
    peaceful: false,
    isUnique : false,
    fieldType : TYPE.DUNGEON,
    dungeonForceEntrance: true,
    
    minObjects : 0,
    maxObjects : 0,
    guarded : false,
    canSave : true,
    pointOfNoReturn : false,
    ephemeral : false,
    requiredEvents : [
    ],
    possibleObjects : [],
    requiredObjects : [],
    mapHint: {},
    onCreate ::(field, island){},
    onVisit ::(field, island) {}
    
  }
)
Field.database.newEntry(
  data: {
    id: 'Abandoned Town',
    legendName: 'Town',
    rarity : 400,        
    symbol : 'x',
    peaceful: false,
    isUnique : false,
    fieldType : TYPE.DUNGEON,
    canSave : true,
    dungeonForceEntrance: true,
    guarded : false,
    minObjects : 0,
    maxObjects : 0,
    pointOfNoReturn : false,
    ephemeral : false,
    requiredEvents : [
    ],
    possibleObjects : [],
    requiredObjects : [],
    mapHint: {},        
    onCreate ::(field, island){},
    onVisit ::(field, island) {}
  }
)
*/
}


@:makeBlueprintSingle::(this, state, data) {
  @:Map = import(module:'core/map.mt');
  @:Location = import(module:'base/map/location.mt');

  @:buffer = 50;


  // first pick a random pattern 
  @:pattern = random.pickArrayItem(:data.patterns->values)

  @:top = pattern.top + buffer;
  @:left = pattern.left + buffer;
  
  @:map = state.map;


  foreach(pattern.scenery) ::(k, v) {
    @:next = v;
    
    map.setSceneryIndex(
      x : left + next[0],
      y : top + next[1],
      symbol : map.addScenerySymbol(:next[2])
    )
  }


  foreach(pattern.walls) ::(k, v) {
    @:next = v;
    
    map.enableWall(
      x : left + next[0],
      y : top + next[1]
    )
  }

  foreach(pattern.mapEvents) ::(k, next) {
    this.addEvent(
      id : next[2],
      x : left + next[0],
      y : top + next[1]
    );
  }

  foreach(pattern.mapObjects) ::(k, v) {
    @:next = v;
    
    foreach(next[2]) ::(index, id) {
      @:data = pattern.objects[id];
      this.addLocationFromSpecification(
        data,
        x : left + next[0],
        y : top + next[1]
      );
    }
  }


  foreach(pattern.areas) ::(k, v) {
    @:next = v;
    map.addArea(:Map.Area.new(
      x : left + next[0],
      y : top + next[1],
      width: next[2],
      height: next[3]
    ));
  }


  



 
}

@:makeBlueprintCollage ::(this, state) {
  error(detail:'Not working yet!');
}

// uses the json blueprint to create a map
@:makeBlueprint::(this, state) {
  @:self = state.base.fieldType;
  
  if(self.single)
    makeBlueprintSingle(this, state, data:self.data)
  else
    makeBlueprintCollage(this, state, data:self.data)
  
}

@unloadList = [];
@:Field = databaseItemMutatorClass.create(  
  name : 'Wyvern.Field',
  statics : {
    TYPE : {get ::<- TYPE},
    TRAIT : {get ::<- TRAIT}


  },
  items : {
    worldID : 0,
    name : '',
    x : 0,
    y : 0,
    discovered : false,
    peaceful : false,
    floor : 0,
    map : empty,
    steps: 0,
    data : empty,
    events : empty,
    mapEntityController : empty,
    overrideTitle : '',
    symbol : '',
  },
  
  database : Database.new(
    name : 'Wyvern.Field.Base',
    attributes : {
      id : String,
      name: String,
      symbol : String,
      
      fieldEvents : random.Quota.type,
      objects : random.Quota.type,

      eventPreference : Number,
      fieldType: Any,
      mapHint : Object,
      /*
        onCreate : Function,
        onVisit : Function,
        onIncrementTime : Function,
        onStep : Function,
      */
      events : Object,
      traits : Number
    },
    reset,
    knownEvents : [
      'onLoadContent',
      'onCreate',
      'onVisit',
      'onLeave',
      'onIncrementTime',
      'onStep',
      'onAddLocation',
      'onRemoveLocation'
    ]
  ),

  
  define :::(this, state) {
    @:MapEntity = import(module:'base/map/mapentity.mt');
    @:NameGen = import(module:'base/namegen.mt');
    @:DungeonMap = import(module:'base/map/dungeon.mt');
    @:StructureMap = import(module:'base/map/structure.mt');
    @:distance = import(module:'core/distance.mt');
    @:LoadableClass = import(module:'core/data/loadableclass.mt');
    @:Map = import(module:'core/map.mt');
    @:windowEvent = import(module:'core/windowevent.mt');
    @:canvas = import(module:'core/graphics/canvas.mt');
    @:Location = import(module:'base/map/location.mt');
    @:FieldEvent = import(module:'base/event/field.mt');

    @island_;

    @:world = import(module:'base/world.mt');
    
    @onMapItemChange = ::(detail) {
      when (windowEvent.getTopTag() == 'LANDMARK_VISIT' + this.worldID ||
          windowEvent.getTopTag() == 'LANDMARK_VISIT') empty;
      this.invalidateTravelCache();
    } 
    @:registerMapEvents ::{
      state.map.events.installHook(
        event: 'onSetItem',
        hook : onMapItemChange
      );
      state.map.events.installHook(
        event: 'onRemoveItem',
        hook : onMapItemChange
      );
      state.map.events.installHook(
        event: 'onMoveItem',
        hook : onMapItemChange
      );
    }
    
    @:unregisterMapEvents ::{
      state.map.events.uninstallHook(event: 'onSetItem', hook:onMapItemChange);
      state.map.events.uninstallHook(event: 'onRemoveItem', hook:onMapItemChange);
      state.map.events.uninstallHook(event: 'onMoveItem', hook:onMapItemChange);
    }


    @:nearby = {};
    @:setNearby::(newNearby) {
      @:removed = [];
      @:new = [];

      @:checked = {};
      foreach(newNearby) ::(k, v) {
        checked[v] = true;
        when (nearby[v] == true) empty;
        new->push(:v);
      }

      // get who was removed
      foreach(nearby) ::(k, v) {
        if (checked[k] != true)
          removed->push(:k);   
      }

      foreach(new) ::(k, v) {
        nearby[v] = true;
        v.partyEntered();
        this.map.discover(:v);
      }    
      
      foreach(removed) ::(k, v) {
        nearby->remove(key:v);
        v.partyLeft();
      }    
    }

    
    
    

    
    
    

    @:Entity = import(module:'base/entity.mt');

    @:loadContent::(base) {
      @makeListUnique ::(list) {
        @:unique = {};
        foreach(list) ::(k, v) {
          unique[v] = true;
        }
        return unique->keys;
      }
      
      // remove requested uniques
      @:objects = ::<= {
        @:src = random.Quota.generateList(quota:base.objects);
        @visited = {};
        @output = [];
        foreach(src) ::(k, v) {
          when (
            base.fieldType == TYPE.DUNGEON &&
            Location.database.find(:v.id).hasTraits(:Location.TRAIT.ONE_PER_FIELD) && visited[v]
          ) empty
          
          visited[v] = true;
          output->push(:v);
        }
        return output;
      }
      
      
      
      
      @:setupLocations = ::(objects) {
        foreach(objects) ::(k, v) {
          @:loc = this.createLocationFromSpecification(:v);
          this.addLocation(location:loc);
        }
      }
      
      
      if (base.fieldType.blueprint) {
        state.map = Map.new(parent:this);
        makeBlueprint(this, state); 
      } else
      if (base.fieldType == TYPE.DUNGEON) ::<= {
        state.map = DungeonMap.create(parent:this, mapHint: base.mapHint);
        @entrance;
        if (base.hasTraits(:Field.TRAIT.DUNGEON_FORCE_ENTRANCE)) ::<= {
          entrance = Location.new(field: this, base:Location.database.find(:'base:ladder'));
          this.addLocation(location:entrance);
        }
        setupLocations(:objects);

        if (base.hasTraits(:Field.TRAIT.DUNGEON_FORCE_ENTRANCE)) ::<= {
          @:loc = this.getLocationPositions(:entrance)[0];
          state.map.setPointer(x:loc.x, y:loc.y);
        } else {
          this.movePointerToRandomArea();        
        }

      } else if (base.fieldType == TYPE.STRUCTURE) ::<= {        
        // handles portal adding and such
        state.map = Map.new(parent:this);
        StructureMap(
          mapHint:base.mapHint, 
          field:this,
          objects : objects
        );
      } else ::<= {
        state.map = Map.new(parent:this);
      }
      registerMapEvents();

      
      /*
      [0, Random.integer(from:base.minObjects, to:base.maxObjects)]->for(do:::(i) {
        locations->push(value:island.newInhabitant());      
      });
      */
   







      state.map.title = state.name;

     
      
      
      state.events = makeListUnique(:
        random.Quota.generateList(
          quota: base.fieldEvents,
          fillMissing ::<- 
            FieldEvent.database.getRandomFiltered(::(value) <- 
              value.kind == base.eventPreference &&
              value.tier <= island_.tier &&
              value.hasNoTrait(:FieldEvent.TRAIT.SPECIAL)
          ).id
        )
      )->map(::(value) <- 
        FieldEvent.new(
          parent : this,
          base : FieldEvent.database.find(:value)
        )
      );
      
      
      state.mapEntityController = MapEntity.Controller.new(parent:this);
      this.base.emit(event:'onLoadContent', field:this);    
      

    }
    

    


    this.interface =  {
      initialize ::(parent, island) {
        @:Island = import(module:'base/map/island.mt');
        if (parent->type == Island.type)
          island = parent
        // backup: just take the current world's island
        if (island == empty)  
          island = import(:'base/world.mt').island;
          
        if (island == empty)
          error(:'A field MUST be initialized with an island or parent.');

        island_ = island;
        
        if (state.map != empty)
          registerMapEvents();
      },
      
      afterLoad ::() {
        if (state.base.id != 'base:midmap-field')
          island_.registerField(:this);
      },

      defaultLoad::(base, floorHint, data){
        state.worldID = world.getNextID();
        state.floor = 0;
        state.steps = 0;
        state.events = [];
        state.symbol = base.symbol;
        if (data != empty)
          state.data = data
        else
          state.data = {};

        state.base = base;
        state.peaceful = base.hasTraits(:TRAIT.PEACEFUL)

        if (floorHint != empty) ::<= {
          state.floor = floorHint;
          state.floor => Number;
        }

        state.name = base.name
          


        this.base.emit(event:'onCreate', field:this, island:island_);    
        
      },

      save :: {
        return state.save();
      },
      load ::(serialized) { 
        if (serialized.isSparse) ::<= {
          @:sparse = StateType.new();
          sparse.load(parent:this, serialized);
          this.defaultLoad(
            base: sparse.base,
            floorHint: sparse.floorHint
          )   
        } else ::<= {
          state.load(parent:this, serialized, loadFirst: ['map'])
        }
        if (state.mapEntityController != empty)
          state.mapEntityController.initialize(parent:this);
      },


      worldID : {
        get ::<- state.worldID
      },
      
      // can modify
      events : {
        get ::<- state.events
      },
    
      description : {
        get :: {
          @:locations = this.locations;
          @out = state.name + ', a ' + state.base.name;
          if (locations->keycount > 0) ::<={
            out = out + ' with ' + locations->keycount + ' locations';//:\n';
            //foreach(in:locations, do:::(index, inhabitant) {
            //  out = out + '   ' + inhabitant.name + ', a ' + inhabitant.species.name + ' ' + inhabitant.profession.name +'\n';
            //});
          }
          return out;
        }
      },
      
      loadContent ::{
        @:base = state.base;        
        if (state.map == empty)
          loadContent(base);              
      },
      
      // convenience function for dungeons. Digs a bottom-facing 
      // hole, clearing out 2 of the southmost walls, replacing them 
      // with portals, and adding a light source at that location
      digEntrance::(linkedPortalID) {
        when(state.map == empty) error(:'Tried to dig an entrance on an unloaded field');
        // lets use locations. start at the highest y value location, 
        // then explore layer by layer
        @:bounds = state.map.estimateBounds();


        @:location = ::? {
          for(bounds.maxY, bounds.minY) ::(y) {
            for(bounds.minX, bounds.maxX) ::(x) {
              if (
                 state.map.isWalled(x,     y) &&
                 state.map.isWalled(x:x+1, y) &&
                !state.map.isWalled(x,     y:y-1) &&
                !state.map.isWalled(x:x+1, y:y-1)
              ) send(:{x:x, y:y})
            }
          }
        }
        
          // welp. give up and just add a ladder i guess LMAO
        when(location == empty)
          this.addLocationFromSpecification(
            data: {
              id:'base:portal',
              overrideSymbol : '=',
              data : {
                linkedPortalID : linkedPortalID
              }
            }
          );        

        state.map.disableWall(x:location.x,   y:location.y);
        state.map.disableWall(x:location.x+1, y:location.y);
        state.map.enableWall(x:location.x-1,   y:location.y+1);
        state.map.enableWall(x:location.x+2,   y:location.y+1);

        state.map.enableWall(x:location.x,   y:location.y+1);
        state.map.enableWall(x:location.x+1, y:location.y+1);
        state.map.setSceneryIndex(x:location.x, y:location.y, symbol:state.map.addScenerySymbol(:'_'));
        state.map.setSceneryIndex(x:location.x+1, y:location.y, symbol:state.map.addScenerySymbol(:'_'));
        state.map.setSceneryIndex(x:location.x, y:location.y+1, symbol:state.map.addScenerySymbol(:'`'));
        state.map.setSceneryIndex(x:location.x+1, y:location.y+1, symbol:state.map.addScenerySymbol(:'`'));


        this.addPortal(
          x: location.x, 
          y: location.y,
          width: 2,
          height: 1,
          
          portalData : {
            linkedPortalID : linkedPortalID,
            symbol : '▓'        
          }
        );
      },
      
      // marks the field for unloading.
      // For now this unloading happens in between a level transition
      unloadContent ::{
        unloadList->push(:this);
      },
      
      forceUnloadContent ::{
        if (state.map != empty) {
          @:island = this.island;
          foreach(this.locations) ::(k, location) {
            this.island.unregisterLocation(:location);
          }
          unregisterMapEvents();
        }
        state.map = empty;
      },
      
      name : {
        get :: {
          return state.name;        
        },
        
        set ::(value) {
          state.name = value;
          if (state.map)
            state.map.title = value;
        }
      },
      
      

      peaceful : {
        get :: <- state.peaceful,
        set ::(value) <- state.peaceful = value
      },

      floor : {
        get :: <- state.floor
      },

      // adds a special location that teleports to a different field 
      // within the same island.     
      //
      // Portal data can contain:
      /*
      {
        // ID used to tether an "endpoint" to the portal.
        // Must share with that end point.
        linkedPortalID: 'some-marker',
        

        // the ID of a field to warp to.
        // Fields created this way are generated on-the-fly 
        // upon first visiting the portal. 
        // Equivalent to setting location.portal.destinationFieldDatabaseID
        linkedPortalFieldID : 'base:field-id'
        
        // optional symbol to identify the structure associated with the portal
        // More often than not override symbols are blank
        symbol : '*',
        
        // public name to use for the portal
        name : '',
      
        // Optional any-data to pass to the field 
        data : {
          someData : thing
        }
      }
      */
      addPortal ::(x, y, width, height, portalData) {
        if (portalData != empty && portalData.symbol == empty)
          portalData.symbol = '';

        @:location = Location.new(
          field: this,
          base:Location.database.find(:'base:portal'), 
          data: portalData
        );
        
        location.halo = false;
        location.symbol = '';


        this.addLocation(
          location,
          x,
          y,
          width, height
        );
        return location;
      },
      
      // Shortcut to invalidate 
      invalidateTravelCache ::{
        windowEvent.invalidateCache(
          :'LANDMARK_VISIT' + this.worldID
        );
        windowEvent.invalidateCache(
          :'LANDMARK_TRAVEL'
        );
      },


      // enters the travel ui state, bringing the user to the 
      // interactive travel menu for this field.
      //
      // onLoad is called within the "loading spot" of the transition 
      //
      // onReady is called in a queued event RIGHT before 
      // the cursorMove event for the travel.
      //
      // startAnimationRenderable is a renderable that will be used 
      // for the starting visual for the transition animation.
      //
      // skipAnimation is whether to skip the transition from the travel
      travel ::(onLoad, onReady, startAnimationRenderable, skipAnimation) {  
        when(this == this.island.midmap) 
          this.island.travel(onLoad, onReady, startAnimationRenderable, skipAnimation);



        @:windowEvent = import(module:'core/windowevent.mt');
        if (windowEvent.autoSkipAnimations)
          skipAnimation = true    


        @:world = import(module:'base/world.mt');
        if (world.field != this) ::<= {
          error(:'The current field isnt the one being traveled to!')
        }
        @:jumpTag = 'LANDMARK_VISIT' + this.worldID;

        @:hud = import(:'core/graphics/hud.mt');
        @:partyOptions = import(module:'base/widgets/partyoptions.mt');
        @:Island = import(module:'base/map/island.mt');


        @:party = world.party;
        @:field = this;
        field.updateTitle();
        @:island = this.island;                    
        
        windowEvent.removeTag(:jumpTag)
        
        @stepCount = 0;
        @choiceActions = [];
        @locationsNearby = [];


        @:refreshNearby::{
          locationsNearby = [
            ...field.map.getNamedItemsUnderPointerRadius(:7)->filter(::(value) <- value.data.base.hasTraits(:Location.TRAIT.EXTENDED_INTERACT_RANGE)),
            ...field.map.getNamedItemsUnderPointerRadius(:3)->filter(::(value) <- value.data.base.hasNoTrait (:Location.TRAIT.EXTENDED_INTERACT_RANGE))
          ]->map(::(value) <- value.data);
          setNearby(:locationsNearby->filter(::(value) <- value.base.hasNoTrait(:Location.TRAIT.INVISIBLE)));
        }

        @:fieldChoices = ::{
          @fieldOptions;
          windowEvent.queueChoices(
            leftWeight: 1,
            topWeight: 1,
            prompt: 'What next?',
            keep:true,
            canCancel:true,
            jumpTag:'LANDMARK_TRAVEL',
            colorHints ::{
              @colorHints = {}
              foreach(locationsNearby)::(index, arr) {
                when(arr.interactive == false) empty;
                if (arr.nameColorHint != empty)
                  colorHints = {...colorHints, ...arr.nameColorHint};
              }
              return colorHints
            },
            onGetChoices ::{
              refreshNearby();
              fieldOptions = [...world.scenario.base.interactionsWalk]->filter(by::(value) <- value.filter(island, field));
              
              choiceActions = [];
              @:choices = [];

              
              if (locationsNearby != empty) ::<= {
                foreach(locationsNearby)::(i, loc) {
                  if (loc.canInteract()) ::<= {
                    choices->push(value:'Check ' + loc.name);
                    choiceActions->push(::{
                      loc.interact();                  
                    });
                  }
                }
              }              
              
              foreach(fieldOptions) ::(k, value) {
                choices->push(:value.name);
                choiceActions->push(::{
                  value.select(island, field);                
                });       
              }
              
              choices->push(value: 'Options');
              choiceActions->push(::{
                @:options = [...world.scenario.base.interactionsOptions]->filter(by::(value) <- value.filter(island, field));
                @:choices = [...options]->map(to::(value) <- value.name);

                windowEvent.queueChoices(
                  leftWeight: 1,
                  topWeight: 1,
                  prompt: 'Options',
                  canCancel : true,
                  keep: true,
                  choices,
                  onChoice::(choice) {
                    when(choice == 0) empty;
                    options[choice-1].select(island, field);
                  }
                );              
              });
              


              return choices;        
            },
            onChoice::(choice) {
              choiceActions[choice-1]();
            }
          );
        }

        @cursorMoveRenderable = {
          render::{
            if (onReady != empty) {
              onReady();
              onReady = empty;
            } 

            when(field.map == empty) canvas.fill();
            field.map.render();

            hud.render(island, field);
            
            when(nearby == empty || nearby->keycount == 0) empty;
            
            @:nearbySet = nearby->keys;
            nearbySet->sort(::(a, b) <- a.name < b.name)
            
            @:lines = [];
            @colorHints = {}
            foreach(nearbySet)::(index, arr) {
              when(arr.interactive == false) empty;
              lines->push(value:arr.name);
              if (arr.nameColorHint != empty)
                colorHints = {...colorHints, ...arr.nameColorHint};
            }
            
            if (lines->size > 0)
              canvas.renderTextFrameGeneral(
                leftWeight: 1,
                topWeight: 1,
                lines,
                title: 'Arrived at:'
              );
            if (colorHints->keycount > 0)
              canvas.setColorHints(:colorHints);
          }
        };
        
        @:startup ::{
          if (unloadList->size > 0) {
            foreach(unloadList) ::(k, v) {
              v.forceUnloadContent();
            }
            unloadList = [];
          } 
            
        
          this.loadContent();
          @where = onLoad
          if (where != empty) ::<= {
            where(field);
          }
          foreach(world.party.quests) ::(k, quest) {
            quest.enterField(:this);
          }
        }
        
        if (skipAnimation != true)
          windowEvent.queueTransition(
            kind:windowEvent.TRANSITION.FADE_TO_BLACK, 
            renderableStart: if (startAnimationRenderable == empty) empty else ({
              render :: {
                startAnimationRenderable.render();
              }
            }),
            renderableMiddle: {
              render :: {
                startup();
                field.map.render();
              }
            }
          )


        windowEvent.queueCursorMove(
          jumpTag,
          onMenu ::{
            fieldChoices()
          },
          renderable: cursorMoveRenderable,
          onMove ::(choice) {
          
            // move by one unit in that direction
            // or ON it if its within one unit.
            when(!field.map.movePointerAdjacent(
              x: if (choice == windowEvent.CURSOR_ACTIONS.RIGHT) 1 else if (choice == windowEvent.CURSOR_ACTIONS.LEFT) -1 else 0,
              y: if (choice == windowEvent.CURSOR_ACTIONS.DOWN)  1 else if (choice == windowEvent.CURSOR_ACTIONS.UP)   -1 else 0
            )) empty;
            stepCount += 1;

            
            // every 5 steps, heal 1% HP if below 1/5th health
            if (stepCount % 15 == 0) ::<= {
              foreach(party.members)::(i, member) {
                if (member.hp < member.stats.HP * 0.2)
                  member.heal(amount:(member.stats.HP * 0.01)->ceil);
              }
            }
            
            // cancel if we've arrived somewhere
            refreshNearby();


            world.incrementTime(isStep:true);
            field.step();

          }        
        )      
        if (skipAnimation == true)
          startup();



      },

      // Makes this field the "current" field that 
      // the party is within.
      //
      visit ::  {

        @:field = this;
        @:world = import(module:'base/world.mt');
        when(world.field == this) empty;
        when (state.base.emit(event:'onVisit', field:this, island:field.island) == false) false;

        if (world.field)
          world.field.leave();
          
          
        @:old = world.field;
        world.field = this;  

        foreach(world.party.members) ::(k, v) {
          v.addOpinion(
            fullName : 'the ' + field.name
          );
        }
        foreach(this.locations) ::(k, v) {
          v.base.emit(event:'onFieldEnter', location:v);
        }
        foreach(state.events) ::(k, event) {
          event.fieldEntered()
        }
        

      },
      
      
      updateTitle ::(override)  {
        if (override) 
          state.overrideTitle = override;

        when (this.map == empty) empty;          
        when (state.overrideTitle != '')
          this.map.title = state.overrideTitle;
        
        this.map.title = this.name + 
          if (state.base.fieldType == TYPE.DUNGEON) ' - Unknown Time' else 
          (' - ' + world.timeString)
        ;      
      },
      
      symbol : {
        get ::<- state.symbol,
        set ::(value) <- state.symbol = value
      },
      
      legendName : {
        get ::<- state.legendName,
        set ::(value) <- state.legendName = value
      },

      incrementTime ::{
        this.updateTitle();
        
        state.base.emit(event:'onIncrementTime');
        
        foreach(this.locations) ::(k, v) {
          v.incrementTime();
        }

        foreach(state.events) ::(k, event) {
          event.incrementTime();
        }
      },

      steps : {
        get ::<- state.steps
      },

      // represents a step made within the field.
      step :: {
        // error log mention todo? 
        when(state.map == empty) empty;
        
        state.base.emit(event:'onStep', field:this, island:this.island);
        state.mapEntityController.step();

        foreach(this.locations) ::(k, v) {
          v.base.emit(event:'onFieldStep', location:v);
        }

        foreach(world.party.quests) ::(k, v) {
          v.step(field:this, island:this.island);
        }

        foreach(state.events) ::(k, event) {
          event.step();
        }
        



        
        foreach(state.events) ::(k, event) {
          event.step();
        }

        @:locations = state.map.getItemsUnderPointer();
        if (locations->type == Object) ::<= {
          foreach(locations) ::(k, v) {
            if (v.data->type == Location.type) ::<= {
              v.data.base.emit(event:'onStep', entities: world.party.members, location:v.data);
            }
          }
        }
        world.party.step();
        state.steps += 1;                


        when(state.base.fieldType == TYPE.STRUCTURE) ::<= {
          if (this.peaceful == false) ::<= {
            if (((state.steps != 0) && state.steps % 30 == 0) && random.number() > 0.7) ::<= {
              @:Scene = import(module:'base/scene.mt');            
              Scene.start(id:'base:scene_guards0', onDone::{}, location:empty, field:this);
            }
          }
        }
        
      },
      
      mapEntityController : {
        get ::<- state.mapEntityController
      },
      
      kind : {
        get :: {
          return state.base.name;
        }
      },
      
      gate : {
        get :: {
          @:locations = this.locations;
          @:index = locations->findIndexCondition(::(value) {
            return value.base.id == 'base:entrance'
          });
          when (index != -1)
            locations[index];
        }
      },
      discover :: {
        @:world = import(module:'base/world.mt');
        @:windowEvent = import(module:'core/windowevent.mt');
        if (!state.discovered)
          if (world.party.inventory.items->filter(by:::(value) <- value.base.name == 'Runestone')->keycount != 0) ::<= {
            world.storyFlags.data_locationsDiscovered += 1;
            windowEvent.queueMessage(text:'Location found! ' + world.storyFlags.data_locationsDiscovered + ' / ' 
                                 + world.storyFlags.data_locationsNeeded + ' locations.');         
          }
        state.discovered = true;
      },
      
      discovered : {
        get ::<- state.discovered
      },
      
      locations : {
        get :: {
          when(state.map == empty) [];
          return state.map.getAllItemData()->filter(by:::(value) <- value->type == Location.type)
        }
      },
      island : {
        get ::<- island_,
        set ::(value) <- island_ = value
      },
      
      movePointerToRandomArea ::{
        @:area = state.map.getRandomEmptyArea();
        state.map.setPointer(
          x:area.x + (area.width/2)->floor,
          y:area.y + (area.height/2)->floor
        );      
      },
      
      getRandomEmptyPosition ::{
        when (state.map.areas->size == 0) empty;
        @:area = state.map.getRandomEmptyArea();
        return { 
          x:area.x + (area.width/2)->floor,
          y:area.y + (area.height/2)->floor
        }
      },
      
      data : {
        get ::<- state.data
      },

      addEvent ::(id, x, y) {
        @:event = FieldEvent.new(
          parent: this,
          base: FieldEvent.database.find(:id),
          x, y
        )
        state.events->push(value:event);
        return event
      },
      
      removeEvent ::(event => FieldEvent.type) {
        state.events = state.events->filter(::(value) <- value != event);
      },


      removeLocation ::(location => Location.type) {
        when (state.map.getItem(:location) == empty) empty;
        state.map.removeItem(data:location);
        windowEvent.invalidateCache(:'VisitField');
        state.base.emit(event:'onRemoveLocation', field:this, location);

      },
      

      addLocationFromSpecification::(data, x, y) {
        @:location = Location.new(
          base : Location.database.find(:data.id),
          field : this,
          data: data.data
        );
        
        if (data.symbol != '' && data.symbol != empty)
          location.symbol = data.symbol
          
        match(data.haloMode) {
          (0): empty,
          (1): location.halo = true,
          (2): location.halo = false
        }
        this.addLocation(
          location,
          x, y, 
          width: 1,
          height : 1
        );      
      },


      addLocation ::(location, x, y, width, height, traits) {
        location.field = this;
        @:loc = location;
       
        
        if (traits == empty)
          traits = 0
          
        if (loc.halo)
          traits |= Map.TRAIT.HAS_HALO;
        

        
        if (state.base.hasTraits(:TRAIT.NOTHING_HIDDEN) || location.base.hasTraits(:Location.TRAIT.INVISIBLE))
          traits |= Map.TRAIT.DISCOVERED
             

        if (x == empty || y == empty) {
          @:loc = state.map.claimRandomEmptyLocation()

          x = loc.x
          y = loc.y

        }



        ::<={
          when (width == empty && height == empty)
            state.map.setItem(data:loc, x:x, y:y, symbol: loc.symbol, traits, name:loc.name);
          for(x, width + x) ::(ix) {
            for(y, height + y) ::(iy) {
              state.map.setItem(data:loc, x:ix, y:iy, symbol: loc.symbol, traits, name:loc.name);            
            }
          }
        }



        windowEvent.invalidateCache(:'VisitField');
        state.base.emit(event:'onAddLocation', field:this, location);
        location.signalOnAddLocation();
        return loc;      

      },

      getLocationPositions ::(location => Location.type) {
        @:items = state.map.getItems(:location);
        when(items == empty || items->size == 0) [];
        items->map(::(value) <- {x:value.x, y:value.y});
        return items;
      },
      
      
      
      leave ::{
        foreach(this.locations) ::(k, v) {
          v.base.emit(event:'onFieldLeave', location:v);
        }
        state.base.emit(event:'onLeave', field:this, island:this.island)
        foreach(state.events) ::(k, event) {
          event.fieldLeft()
        }

        setNearby(:[]);
      },
      
      island : {
        get ::<- island_
      },

      // creates a location from a Field object specification
      createLocationFromSpecification::(spec) {
        @:Location = import(module:'base/map/location.mt');
        @:loc = Location.new(
          field: this,
          base: Location.database.find(:spec.id),
          data : spec.data
        );
        
        if (spec.overrideSymbol != empty) ::<= {
          spec.overrideSymbol => String
          loc.symbol = spec.overrideSymbol
        }
          
        if (spec.overrideName != empty) ::<= {
          spec.overrideName => String
          loc.name = spec.overrideName
        }
      
        return loc
      },
      
      map : {
        get ::<- state.map
      }
    }
  }
);


return Field;
