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
@:random = import(module:'core/random.mt');
@:NameGen = import(module:'base/namegen.mt');
@:Species = import(module:'base/entity/species.mt');
@:Entity = import(module:'base/entity.mt');
@:Field = import(module:'base/map/field.mt');
@:windowEvent = import(module:'core/windowevent.mt');
@:canvas = import(module:'core/graphics/canvas.mt');
@:LargeMap = import(module:'base/map/large.mt');
@:Party = import(module:'base/party.mt');
@:Profession = import(module:'base/entity/profession.mt');
@:IslandEvent = import(module:'base/event/island.mt');
@:State = import(module:'core/data/state.mt');
@:databaseItemMutatorClass = import(module:'core/data/databaseitemmutatorclass.mt');
@:Database = import(module:'core/data/database.mt');
@:correctA = import(module:'base/util/correcta.mt');
@:Map = import(module:'core/map.mt');
@:BiomeCell = import(module:'base/map/biomecell.mt');
@:Landmark = import(module:'base/map/landmark.mt');
@:Location = import(module:'base/map/location.mt');
@:distance = import(module:'core/distance.mt');

@:CLIMATE = {
  WARM : 0,
  TEMPERATE : 1,
  DRY : 2,
  RAINY : 3,
  HUMID : 4,
  SNOWY : 5,
  COLD : 6
}

@:hexKey = [
  '0',
  '1',
  '2',
  '3',
  '4',
  '5',
  '6',
  '7',
  '8',
  '9',
  'a',
  'b',
  'c',
  'd',
  'e',
  'f'
];

@:TRAIT = {
  // Diverse islands ignore the species predisposition.
  // An inhabitant can be any non-special species.
  DIVERSE : 1,
  
  SPECIAL : 2,
  
  // the island skips generation entirely.
  EMPTY : 4
}

@:levelGen ::(level) {
  when(level <= 8) level;
  when(level < 16) (level + random.integer(from:-1, to:1));
  @:dev = level * 0.2;
  @min = level-dev;
  @max = level+dev;
  if (min < 0) min = 1;
  if (max < 0) max = 1;
  return random.integer(from:min, to:max);
}

@:reset = :: {

Island.database.newEntry(
  data : {
    id : 'base:none',
    landmarks : random.Quota.create(),
    events : random.Quota.create(),
    biomes : random.Quota.create(),
    
    minSize : 1,//80,
    maxSize : 1, //130,
    traits : TRAIT.SPECIAL | TRAIT.EMPTY,
    
    overrideSpecies : empty,
    overrideNativeCreatures : empty,
    overridePossibleEvents : empty,
    overrideClimate : empty,  
  }
)


Island.database.newEntry(
  data : {
    id : 'base:starting-island',
    
    landmarks : random.Quota.create(
      required : [
        'base:town-start',
        'base:wyvern-gate',
        'base:cave',
        'base:cave',
        'base:cave',
        'base:cave',
        'base:cave',
        'base:mine',
        'base:mine',
      ]
    ),
    
    events : random.Quota.create(
      required : [
        'base:bbq',
        'base:weather:1',
        'base:camp-out',
        'base:encounter:normal'      
      ]
    ),
    
    
    biomes : random.Quota.create(
      required : [
        'base:plains',
        'base:forest',
        'base:wildflower',
        'base:mountains',
        'base:thick-forest',
        //'╿', '.', '^', ',', 'Y'
      ]
    ),
    minSize : 40,//80,
    maxSize : 60, //130,
    traits : TRAIT.DIVERSE | TRAIT.SPECIAL,
    
    overrideSpecies : empty,
    overrideNativeCreatures : empty,
    overridePossibleEvents : empty,
    overrideClimate : empty,  
  }
)


Island.database.newEntry(
  data : {
    id : 'base:normal-island',
    landmarks : random.Quota.create(
      min: 6,
      max : 10,
      required : [
        'base:wyvern-gate',
        'base:lost-shrine',
        'base:mine',
      ],

      possible : [
        {value:'base:city', rarity: 30},
        {value:'base:town', rarity: 10},
        {value:'base:forest', rarity: 20},
        {value:'base:villa', rarity: 40},
        {value:'base:mine', rarity: 20},
        {value:'base:cave', rarity: 10},
        {value:'base:village', rarity: 50}
      ]
    ),
    
    events : random.Quota.create(
      required : [
        'base:bbq',
        'base:weather:1',
        'base:camp-out',
        'base:encounter:normal'
      ]
    ),
    
    biomes : random.Quota.create(
      required : [
        'base:plains',
        'base:forest',
        'base:wildflower',
        'base:mountains',
        'base:thick-forest'

        //'╿', '.', '^', ',',
        //')', '(', ']', ']', '/',
        //'+', '~', '=', '|', '>',
        //'<', '*', '%', '-', '_'
      ]
    ),

    minSize : 30,//80,
    maxSize : 130, //130,
    traits : 0,
    overrideSpecies : empty,
    overrideNativeCreatures : empty,
    overridePossibleEvents : empty,
    overrideClimate : empty,  
  }
)


}




@:Island = databaseItemMutatorClass.create(  
  name : 'Wyvern.Island',
  statics : {
    CLIMATE : {get::<-CLIMATE},
    TRAIT : {get::<-TRAIT},
    
    climateToString::(climate) {
      return match(climate) {
        (0): 'warm',
        (1): 'temperate',
        (2): 'dry',
        (3): 'rainy',
        (4): 'humid',
        (5): 'snowy',
        (6): 'cold'     
      }
    },
    
    
    describeEncounterRate::(rate) {
      return match(true) {
        (rate < 0.2): 'It is peaceful.',
        (rate < 0.4): 'It is generally peaceful.',
        (rate < 0.6): 'It is relatively peaceful',
        (rate < 0.8): 'It is slightly chaotic.',
        default: 'It is very chaotic.'
      }
     }
  },
  
  items : {
    name : '',

    // the base of the island
    base : empty,

    // maximum level of encountered individuals
    level : 0,

    // how often encounters happen between turns.
    encounterRate: 0,    

    // Size of the island... Islands are always square-ish
    sizeW : 0,
    sizeH : 0,

    // steps since the last event
    steps : 0,

    // map of the region
    map : empty,

    worldID : -1,


    climate : 0,

    events : empty,


    // the tier of the island. This determines the difficulty
    // tier 0-> enemies have no skills or equips. Large chests drop Fire keys 
    // tier 1-> enemies have 1 to 2 skills, but have no equips. Large chests drop Ice keys 
    // tier 2-> enemies have 1 to 2 skills and have weapons. Large chests drop Thunder keys 
    // tier 3-> enemies have all skills and have equips. Large chests drop Light keys
    // tier 4-> enemies have a random set of all skills and have full equip sets.
    tier : 0,


    // every island has hostile creatures.
    nativeCreatures : empty,

    //Within these, there are 2-6 predominant races per island,
    //usually in order of population distribution
    species : empty,
    
    // Whether the island experiences the normal set of possible events
    possibleEvents : empty,

    data : empty,
    
    // explored areas of the island. May or may not have a map marking
    areas : empty,
    
    // all added landmarks (Landmark.type)
    landmarks : empty,
    
    // controller of the midmap
    midmap : empty,
    
    // List of biome IDs
    biomes : empty
  },
  
  database : Database.new(
    name : 'Wyvern.Island.Base',
    attributes : {
      id : String,
      
      landmarks : random.Quota.type,
      events : random.Quota.type,
      biomes : random.Quota.type,
      
      minSize : Number,
      maxSize : Number,
      
      overrideSpecies : Nullable,
      overrideNativeCreatures : Nullable,
      overridePossibleEvents : Nullable,
      overrideClimate : Nullable,
      traits : Number
    },
    reset
  ),
  
  
  define:::(this, state) {
   
    // the world
    @world_;

    // current party
    @party_;
    
    @fields = [];
    @locations = [];

    @:bridgeAllLandmarks ::{
      @:map = state.map;
      @:bridged = [];
      @:connected = {};
      @:createBridge = ::(from, to) {
        @xfrom = from.x;
        @xto   = to.x;

        @yfrom = from.y;
        @yto   = to.y;

        @:freeSpace::(x, y, ch) {
          //if (map.isWalled(x, y)) ::<= {
            map.setSceneryIndex(x, y, symbol:ch);
            bridged[''+x+','+y] = {x:x, y:y};
            map.disableWall(x, y);
          //}
        }
        
        @:ew = map.addScenerySymbol(:'─');
        @:ns = map.addScenerySymbol(:'│');


        for(xfrom, xto) ::(x) {
          freeSpace(x, y:yfrom, ch:ew)
        }

        for(yfrom, yto) ::(y) {
          freeSpace(x:xto, y, ch:ns)
        }
      }   
      
      @:landmarks = this.landmarks;
      foreach(random.scrambled(:landmarks)) ::(k, self) {
        when (connected[self] != empty) empty;

        @:x = self.x;
        @:y = self.y;
        @closest = empty;
        @closestDist = 999*999;
  
  
        // initial connection is between self and the closest field
        when(connected->keycount == 0) ::<= {
          foreach(landmarks) ::(k, other) {
            when(self == other) empty;
            @:dist = distance(x0:x, y0:y, x1: other.x, y1: other.y);
            if (dist < closestDist) {
              closest = other;
              closestDist = dist;
            }
          }      
          connected[self] = true;
          connected[closest] = true;
          createBridge(from:self, to:closest);
        }

        foreach(connected) ::(other, t) {
          when(self == other) empty;
          @:dist = distance(x0:x, y0:y, x1: other.x, y1: other.y);
          if (dist < closestDist) {
            closest = other;
            closestDist = dist;
          }
        }      

          
        foreach(bridged) ::(k, bridge) {
          @:dist = distance(x0:x, y0:y, x1: bridge.x, y1: bridge.y);
          if (dist < closestDist) {
            closest = bridge;
            closestDist = dist;
          }
        }

        connected[self] = true;
        createBridge(from:self, to:closest);
      } 
    }

    // augments an entity based on the current tier
    @augmentTiered = ::(entity) {
      @:instance = import(:'base/instance.mt');
      @:Arts = import(module:'base/arts.mt');

      // Assigns support arts for every entity.
      @:assignSupportArts::(entity, professionLevel, removeBasicCount) {
        
        for(0, professionLevel) ::(i) {
          entity.autoLevelProfession(:entity.profession);
        }
        entity.equipAllProfessionArts();
      }

    
      @tier = state.tier + 10*instance.y;
      if (instance.y)
        instance.x = true;
      match(tier) {
        (0):::<= {
          assignSupportArts(
            entity,
            professionLevel : 1
          );
        }, // tier zero has no mods 

        // tier 1: learn 1 to 2 skills
        (1):::<= {
          assignSupportArts(
            entity,
            professionLevel : 3
          );
        },
        

        // tier 2: learn 1 to 2 skills and get equips
        (2):::<= {
          
          @:Item = import(module:'base/item.mt');
          // add a weapon
          @:wep = Item.database.getRandomFiltered(
            filter:::(value) <-
              value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
              value.traits & Item.TRAIT.WEAPON
          );
            
          entity.equip(
            slot:Entity.EQUIP_SLOTS.HAND_LR, 
            item:Item.new(
              base:wep,
              materialHint : 'base:iron'
            ), 
            inventory:entity.inventory, 
            silent:true
          );
          
          
          assignSupportArts(
            entity,
            professionLevel : 3
          );


        },
        


        // tier 3: learn 1 to 2 skills and get equips
        (3):::<= {
          
          @:Item = import(module:'base/item.mt');
          // add a weapon
          @:wep = Item.database.getRandomFiltered(
            filter:::(value) <-
              value.hasNoTrait(:Item.TRAIT.UNIQUE)&&
              value.traits & Item.TRAIT.WEAPON
          );
            
          entity.equip(
            slot:Entity.EQUIP_SLOTS.HAND_LR, 
            item:Item.new(
              base: wep,
              materialHint : 'base:iron'
            ), 
            inventory:entity.inventory, 
            silent:true
          );
          
          assignSupportArts(
            entity,
            professionLevel : 6
          );

        },
        
        
        // tier 2: learn 1 to 2 skills and get equips
        default: ::<= {

          
          @:Item = import(module:'base/item.mt');
          // add a weapon
          @:wep = Item.database.getRandomFiltered(
            filter:::(value) <-
              value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
              value.traits & Item.TRAIT.WEAPON
          );
            
          entity.equip(
            slot:Entity.EQUIP_SLOTS.HAND_LR, 
            item:Item.new(
              base:wep,
              rngEnchantHint : true
            ), 
            inventory:entity.inventory, 
            silent:true
          );


          // add some armor!
          @:wep = Item.database.getRandomFiltered(
            filter:::(value) <-
              value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
              value.equipType == Item.TYPE.ARMOR
          );;
            
          entity.equip(
            slot:Entity.EQUIP_SLOTS.ARMOR, 
            item:Item.new(
              base: wep,
              rngEnchantHint : true
            ), 
            inventory:entity.inventory, 
            silent:true
          );

          assignSupportArts(
            entity,
            professionLevel : 12,
            removeBasicCount : 4
          );
        }       
        
        
      }  
      
      entity.equipAllProfessionArts();  
    }


    
    this.interface = {
      initialize:: { 
        @:world = import(module:'base/world.mt');
        @:party = world.party;

        world_ = world;      
        party_ = party;

      },

      
      defaultLoad::(base, createDummy, worldID, levelHint, nameHint, tierHint, possibleEventsHint, hasSpeciesBias) {
        when(createDummy == true) empty;
        @:world = import(module:'base/world.mt');

        @:oldIsland = world.island;
        world.island = this;

        state.midmap = Field.new(parent:this, base: Field.database.find(:'base:midmap-field'));
        state.midmap.loadContent();
        state.midmap.map.progressive = true;
        // chunk pos == overworld map pos


 
        ::<= {
          @factor = random.number()*50+80;
          @sizeW  = (factor)->floor;
          @sizeH  = (factor*0.5)->floor;
          
          state.base = base;
          state.name = NameGen.island();
          state.level = 0;
          state.possibleEvents = if (possibleEventsHint) possibleEventsHint else random.Quota.generateList(quota:base.events)
          state.encounterRate = random.number();
          state.sizeW  = sizeW;
          state.sizeH  = sizeH;
          state.landmarks = [];

          if (state.sizeW < base.minSize) state.sizeW = base.minSize;
          if (state.sizeW > base.maxSize) state.sizeW = base.maxSize;
          if (state.sizeH < base.minSize) state.sizeH = base.minSize;
          if (state.sizeH > base.maxSize) state.sizeH = base.maxSize;

          state.steps = 0;
          state.worldID = worldID;
          state.climate = random.integer(
            from:Island.CLIMATE.WARM, 
            to  :Island.CLIMATE.COLD
          );
          state.events = []; //array of Events
          state.tier = 0;
          state.nativeCreatures = [
            NameGen.creature(),
            NameGen.creature(),
            NameGen.creature()
          ];
          state.species = ::<={
            @rarity = 1;
            return [
              ... Species.getRandomSet(
                  count : 2,
                  filter:::(value) <- (value.traits & Species.TRAIT.SPECIAL) == 0
                )
            ]->map(
              to :::(value) <- {
                species: value.id,
                rarity : rarity *= 1.4
              }
            );
          };
        };
        
      
      
        state.tier = tierHint;

        state.level = levelHint; //(levelHint - random.number() * (levelHint * 0.2))->round;
        if (state.level < 1) state.leven = 1;
        if (nameHint != empty)
          state.name = (nameHint) => String;

        @rarity = 1;

        
    


        
        world.island = oldIsland;
        return this;
      },
      
      
      
      afterLoad ::{          
        // chunk pos == overworld map pos
        breakpoint();
        if (state.midmap) {
          state.midmap.map.chunkEvents.installHook(
            event : 'onCreateChunk',
            hook ::(detail) {
              BiomeCell.activate(
                island:this, 
                x: detail.x, 
                y: detail.y
              );
            }
          )
        }
      },
      
      
      // Takes a good amount of time and overrides the current 
      // visual set.
      // calls end function after
      loadMap ::(onDone, extraFields) {
        @:base = state.base;
        
        @:baseOnDone = ::{
          state.map.title = '';


          

          foreach(random.Quota.generateList(quota:base.landmarks)) ::(i, fieldName) {
            this.addLandmark(
              landmark: Landmark.new(parent:this, base:Landmark.database.find(id:fieldName))
            )          
          }


          if (extraFields != empty) ::<= {
            foreach(extraFields) ::(i, fieldName) {
              this.addLandmark(
                landmark: Landmark.new(parent:this, base:Landmark.database.find(id:fieldName))
              )          
            }
          
          }
          
          bridgeAllLandmarks();
          onDone(:state.map);        
        }
        
        when((base.traits & TRAIT.EMPTY) != 0) ::<= {
          
          @:Map = import(module:'core/map.mt');
          state.map = Map.new();
          state.map.title = '';

          baseOnDone();
        }
        
        @:BiomeCell = import(:'base/map/biomecell.mt');
        state.biomes = random.Quota.generateList(quota:base.biomes);
        LargeMap.create(
          parent:this, 
          sizeW:state.sizeW, 
          sizeH:state.sizeH, 
          // TODO use actual symbols eventually
          symbols:(state.biomes)->map(::(value) <- BiomeCell.find(:value).overworldSymbol),
          onDone ::(map) {
            state.map = map;
            // connect all known fields
            baseOnDone();
          }
        );
        
        







      },

      save ::{
        @:world = import(module:'base/world.mt');
        return state.save();
      },
      load ::(serialized) {
        @:world = import(module:'base/world.mt');
        @:old = world.island;
        world.island = this;
        fields = [];
        locations = [];
        state.load(parent:this, serialized);
        world.island = old;
      },
      
      name : {
        get :: {
          return state.name;
        }
      }, 
      
      description : {
        get :: {
          @:climate = Island.climateToString(climate:state.climate);
          @out = state.name + ' is '+ correctA(:climate) + ' island.';
          if ((state.base.traits & Island.TRAIT.DIVERSE) != 0) ::<= {
            out = out + 'The island is mostly populated by people of ' + Species.find(:state.species[0].species).name + ' and ' + Species.find(:state.species[1].species).name + ' descent. ';          
          }
          
          return out;
        }
      },
      
      //
      explore ::(x, y) {
        /*
        // in most cases just like 100-200 max
        ::? {
          foreach(areas) ::(k, v) {
            if (v.x == x && v.y == y) ::<= {
              v.visit()
            }
          }
        }
      
        @:loc = Field.new(
          x
        ) 
        */
      
      },
      
      worldID : {
        get ::<- state.worldID
      },
      
      sizeW : {
        get ::<- state.sizeW
      },
      sizeH : {
        get ::<- state.sizeH
      },
      
      tier : {
        set ::(value) <- state.tier = value,
        get ::<- state.tier
      },
      
      map : {
        get:: <- state.map
      },
      
      // Field containing the map where "midworld" movement happens.
      midmap : {
        get ::<- state.midmap
      },
      
      
      // represents the passage of time
      incrementTime:: {
        @:world = import(module:'base/world.mt');

        foreach(state.events)::(index, event) {
          event.incrementTime();
        }
        foreach(state.events)::(index, event) {
          if (event.expired) ::<= {
            event.base.emit(event:'onEventEnd', evt:event);          
            state.events->remove(key:state.events->findIndex(value:event));
          }
        }
        
        foreach(this.fields) ::(i, v) {
          v.incrementTime();
        }
        state.midmap.incrementTime();
      },
      
      findLocation ::(id) {
        return locations[''+id];
      },
      
      findField ::(id) {
        when(id == state.midmap.worldID) state.midmap;
        return fields[''+id];
      },      
      
      // represents a physical step in island space (not in a field)
      step :: {      
        state.steps += 1;    

        foreach(state.events)::(index, event) {
          event.step();
        }

        foreach(world_.party.members) ::(k, member) <- member.recharge(:10);
        
        
        when(state.possibleEvents->size == 0) empty;
      
        // every step, an event can occur.
        //if (stepsSinceLastEvent > 200000) ::<= {
        if (state.steps > 20) ::<= {
          if (random.number() > 13 - (state.steps-5) / 5) ::<={
            this.addEvent(
              event:IslandEvent.new(
                base:random.pickArrayItemWeighted(list:state.possibleEvents->map(
                  ::(value) <- IslandEvent.database.find(:value)
                )),
                parent:this
              )
            );            
            state.steps = 0;
          }
        }  
      },
      
      registerField ::(field => Field.type) {
        fields[''+field.worldID] = field;
      },
      
      unregisterField ::(field) {
        fields->remove(key:''+field.worldID);
      },


      registerLocation ::(location => Location.type) {
        locations[''+location.worldID] = location;
      },
      
      unregisterLocation ::(location) {
        locations->remove(key:''+location.worldID);
      },

      
      addLandmark ::(landmark => Landmark.type, x, y) {
        @:Map = import(module:'core/map.mt');

          
        @loc =          
          if (x == empty && y == empty)
            state.map.setItem(
              data:landmark, 
              area: state.map.getRandomEmptyArea(),
              traits : Map.TRAIT.HAS_HALO,
              symbol:landmark.symbol, 
              name:landmark.legendName
            )          
          else
            state.map.setItem(
              data:landmark, 
              x,
              y,
              traits : Map.TRAIT.HAS_HALO,
              symbol:landmark.symbol, 
              name:landmark.legendName
            )


        @:ns = state.map.addScenerySymbol(:'`');
        for(loc.y-1, loc.y+2) ::(y) {
          for(loc.x-1, loc.x+2) ::(x) {
            state.map.setSceneryIndex(x, y, symbol:ns);
          }        
        }


        // center of the location.
        landmark.place(island:this, 
          x:((loc.x * Map.CHUNK_SIZE) + Map.CHUNK_SIZE/2)->floor, 
          y:((loc.y * Map.CHUNK_SIZE) + Map.CHUNK_SIZE/2)->floor
        );
      },
      
      removeField ::(field) {
        state.map.removeItem(
          data:field
        );
      },
      
      addEvent::(event) {
        state.events->push(value:event);
      },
      
      events : {
        get :: <- state.events
      },
                  
      newInhabitant ::(professionHint, levelHint, speciesHint, raw) {
        @species = 
          if (((state.base.traits & TRAIT.DIVERSE) == 0) && random.try(percentSuccess:95))
            random.pickArrayItemWeighted(list:state.species).species
          else
            Species.getRandomFiltered(
              filter:::(value) <- (value.traits & Species.TRAIT.SPECIAL) == 0
            ).id
        ;
          
            
        @:out = Entity.new(
          island: this,
          speciesHint:  if (speciesHint == empty) species else speciesHint,
          levelHint:    if (levelHint == empty) levelGen(:state.level) else levelHint,
          professionHint: if (professionHint == empty) Profession.getRandomFiltered(filter::(value)<-value.learnable).id else professionHint
        );
        
        if (raw != true)
          augmentTiered(entity:out);
        
        return out;
      },
      
      
      species : {
        get :: <- [...state.species]->map(to:::(value) <- value.species)
      },
      
      newAggressor ::(levelHint, professionHint) {
        if (professionHint == empty) 
          professionHint = Profession.getRandomFiltered(filter::(value)<-value.learnable).id

        if (levelHint == empty)
          levelHint = levelGen(:state.level);

        @:angy =  Entity.new(
          island: this,
          speciesHint: random.pickArrayItemWeighted(list:state.species).species,
          levelHint,
          professionHint
        );     
        
        augmentTiered(entity:angy);             
        return angy;  
      },

      newHostileCreature ::(levelHint) {

        @:creatureMod = [
          'Small',
          'Giant',
          'Spotted',
          'Shrieking',
          'Skulking',
          'Menacing',
          'Grotesque'
        ];
        if (levelHint == empty)
          levelHint = levelGen(:state.level);;
        @:angy =  Entity.new(
          island: this,
          speciesHint: 'base:creature',
          levelHint,
          professionHint: 'base:creature'
        );     
        
        @:nameBase = random.pickArrayItem(list:state.nativeCreatures)
        angy.name = nameBase[0] + '-' + nameBase[1];
        angy.nickname = 
          'the ' + 
          (if (random.flipCoin()) '' else random.pickArrayItem(:creatureMod) + ' ') + 
          nameBase[0] + '-' + nameBase[1];
        return angy;  
      },

      getAPosition :: {
        return LargeMap.getAPosition(:state.map);
      },
      
      landmarks : {
        get ::<- [...state.map.getAllItemData()]
      },
      
      fields : {
        get ::<- fields->values
      },

      locations : {
        get ::<- fields->values
      },
      
      level : {
        get ::<- state.level,
        set ::(value) <- state.level = value
      },

      world : {
        get :: {
          return world_;
        }
      },
      
      // Combines island.travel and field.travel in one seamless operation
      // The mechanics of the arguments follow travel()
      travelIntoField::(field, onLoad, onReady, startAnimationRenderable) {
        if (startAnimationRenderable == empty)
          startAnimationRenderable = {
            render ::<- canvas.fill()
          }

        windowEvent.queueCustom(
          renderable : startAnimationRenderable,
          onLeave ::{
            canvas.freeze();
            this.travel(
              skipAnimation: true,
              onLoad ::(field) {
                field.loadContent()
              },
              onReady::{
                field.visit();
                field.travel(
                  startAnimationRenderable,
                  onLoad ::(field){
                    canvas.thaw();
                    if (onLoad) onLoad();
                  },
                  
                  onReady
                )
              }
            );

          }
        )       
        windowEvent.forceResolveNext();
      },
      
      state : {
        get ::<- state
      },

      travelOverworld ::(onLoad, onReady, startAnimationRenderable, skipAnimation) {  
        if (windowEvent.autoSkipAnimations)
          skipAnimation = true    

        @:world = import(module:'base/world.mt');
        @:island = this;
        @:sound = import(module:'core/sound.mt');
        @:jumpTag = 'VisitIslandWORLDID'+this.worldID;
        if (world.island != this) ::<= {
          error(:'The current field isnt the one being traveled to!')
        }

        sound.playBGM(name:'world', loop:true);


        windowEvent.removeTag(:jumpTag);

        
        @enteredChoices = false;
        @underFoot;
        @steps = 0;
        island.map.title = island.name + ' : ' + world.timeString;

        @:visitField::(field) {
          when (field.base.hasTraits(:Field.TRAIT.POINT_OF_NO_RETURN)) ::<= {
            windowEvent.queueMessage(
              text: "It may be difficult to return... "
            );
            windowEvent.queueAskBoolean(
              prompt:'Enter?',
              onChoice::(which) {
                if (which == true) {
                  field.visit();
                  field.travel();
                }
              }
            )
          }
          field.visit();              
          field.travel();
        }


        @islandTravel = ::{
          @:startup ::{

          
            windowEvent.queueCursorMove(
              leftWeight: 1,
              topWeight: 1,
              prompt: 'Traveling...',
              jumpTag,
              onMenu :: {
                islandChoices();
              },
              
              renderable : {
                render ::{
                  this.visit();
                  if (onReady != empty) {
                    onReady();
                    onReady = empty;
                  } 
                  @:hud = import(module:'core/graphics/hud.mt');
                  island.map.render();
                  hud.render(island);
                  when(underFoot == empty || underFoot->size == 0) empty;


                  
                  @:lines = [];
                  foreach(underFoot)::(i, arr) {


                    lines->push(value:arr.data.name);

                    //island.map.setPointer(
                    //  x: arr.x,
                    //  y: arr.y
                    //);
                  
                  }
                  
                  
                  
                  canvas.renderTextFrameGeneral(
                    title: 'Nearby:',
                    topWeight : 1,
                    leftWeight : 1,
                    lines
                  );
                }
              },
              onMove ::(choice) {
                world.field = empty;
                              
                // move by one unit in that direction
                // or ON it if its within one unit.
                island.map.setPointer(
                  x: if (choice == windowEvent.CURSOR_ACTIONS.RIGHT) 1 else if (choice == windowEvent.CURSOR_ACTIONS.LEFT) -1 else 0,
                  y: if (choice == windowEvent.CURSOR_ACTIONS.DOWN)  1 else if (choice == windowEvent.CURSOR_ACTIONS.UP)   -1 else 0
                );
                island.map.title = island.name + ' : ' + world.timeString + '           ';
                steps += 1;
                
                if (steps%4 == 0)
                  world.incrementTime();
                island.step();
                
                // cancel if we've arrived somewhere
                underFoot = island.map.getNamedItemsUnderPointerRadius(radius:5);
                
                foreach(underFoot)::(i, arr) {
                  arr.data.field.discover();
                  island.map.discover(data:arr.data);                      
                }
                @:underunderFoot = island.map.getNamedItemsUnderPointer();
                if (underunderFoot != empty && underunderFoot->size == 1)
                  visitField(:underunderFoot[0].data);                

              }
            );
          }
        

          if (skipAnimation != true)
            windowEvent.queueTransition(
              kind:windowEvent.TRANSITION.FADE_TO_BLACK, 
              renderableStart: startAnimationRenderable,
              renderableMiddle: {
                render :: {
                  startup();
                  this.map.render();
                }
              }
            )
          else
            startup();


        }

        
        
        
        @:islandChoices = ::{   
        
          @islandOptions;
          @choiceActions;
          enteredChoices = true;
          windowEvent.queueChoices(
            leftWeight: 1,
            topWeight: 1,
            prompt: 'What next?',
            //renderable: island.map,
            canCancel : true,
            keep: true,
            jumpTag: 'FieldInteraction',
            onGetChoices ::{
              islandOptions = [...world.scenario.base.interactionsWalk]->filter(by::(value) <- value.filter(island));
              
              @choices = [];
              choiceActions = [];
              @visitable = island.map.getNamedItemsUnderPointerRadius(radius:5);

              if (visitable != empty) ::<= {
                foreach(visitable)::(i, vis) {
                  choices->push(value:'Visit ' + vis.name); 
                  choiceActions->push(::{
                    visitField(:vis.data);                
                  });       
                }
              }
              
              foreach(islandOptions) ::(k, value) {
                choices->push(:value.name);
                choiceActions->push(::{
                  value.select(island);
                  if (!value.keepInteractionMenu && windowEvent.canJumpToTag(name:'FieldInteraction')) ::<= {
                    windowEvent.jumpToTag(name:'FieldInteraction', goBeforeTag:true, doResolveNext:true);
                  }              
                })
              }
              choices->push(value: 'Options');
              choiceActions->push(::{
                @:options = [...world.scenario.base.interactionsOptions]->filter(by::(value) <- value.filter(island));
                @:choices = [...options]->map(to::(value) <- value.name);

                windowEvent.queueChoices(
                  leftWeight: 1,
                  topWeight: 1,
                  prompt: 'Options',
                  canCancel : true,
                  keep: true,
                  jumpTag: 'FieldInteractionOptions',
                  choices,
                  onChoice::(choice) {
                    when(choice == 0) empty;
                    options[choice-1].select(island);
                    if (!options[choice-1].keepInteractionMenu && windowEvent.canJumpToTag(name:'FieldInteractionOptions'))
                      windowEvent.jumpToTag(name:'FieldInteractionOptions', goBeforeTag:true, doResolveNext:true);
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
        islandTravel();        
      },
      
      
      // Analog to field.visit()
      // Sets this island as the active island and implicitly visits it.
      visit :: {        
        @:world = import(module:'base/world.mt');
        when (world.island == this) empty;
        world.island = this;
        @:island = this;
        
        // check if we're AT a location.
        island.map.title = "(Map of " + island.name + ')';

        @hasVisitIsland;
        hasVisitIsland = true;
        
        
      },
      getBiomeCellType::(x, y) {
        @:BiomeCell = import(:'base/map/biomecell.mt');
        @:ch = state.map.sceneryAt(x, y);
        return ::?{
          foreach(state.biomes) ::(k, v) {
            @:biome = BiomeCell.find(id:v);
            if (biome.overworldSymbol == ch)
              send(:biome);
          }

          // special biomes
          foreach([
            'base:road-horizontal',
            'base:road-vertical',
            'base:sky-3',
            'base:sky-2',
            'base:sky-1',
            'base:cliff',
            'base:clearing'
          ]) ::(k, v) {
            @:biome = BiomeCell.find(id:v);
            if (biome.overworldSymbol == ch)
              send(:biome);
          }
        }
        /*
        @:l =  Field.new(base:Field.database.find(id:'base:midmap-chunk'));
        l.loadContent();
        l.map.width = Map.CHUNK_SIZE;
        l.map.height = Map.CHUNK_SIZE;
        l.map.fillSceneryIndex(
          symbol: l.map.addScenerySymbol(:state.map.sceneryAt(x, y))
        );
        
        @:items = state.map.itemsAt(x, y);
        if (items != empty && items->size > 0) {
          l.map.setSceneryIndex(
            x: (l.map.width/2)->floor,
            y: (l.map.height/2)->floor,
            symbol:l.map.addScenerySymbol(:
              items[0].symbol
            )
          )
        }
        breakpoint();
        l.name = this.name;
        return l;
        */
      },
      
      getLandmarkPosition::(landmark) {
        return ::? {
          foreach(state.map.getAllItemData()) ::(k, item) {
            when(item == empty) empty;
            when(item != landmark) empty;
            send(:{
              x : item.x,
              y : item.y
            });
          }
        }
      },

      // enters the travel ui state, bringing the user to the 
      // interactive travel menu for this island.
      // This also removes any existing travel menu for and up to 
      // this one.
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

      travel ::(onLoad, onReady, skipAnimation, startAnimationRenderable){
        @:world = import(module:'base/world.mt');
        world.field = state.midmap;  

        @:island = this;
        @underFoot;
        @:hud = import(module:'core/graphics/hud.mt');
        @:sound = import(module:'core/sound.mt');

        @:jumpTag = 'VisitIslandWORLDID'+this.worldID;
        if (world.island != this) ::<= {
          error(:'The current field isnt the one being traveled to!')
        }

        sound.playBGM(name:'world', loop:true);


        windowEvent.removeTag(:jumpTag);

        
        @enteredChoices = false;
        @underFoot;
        @steps = 0;
        island.map.title = island.name + ' : ' + world.timeString;

        @:visitField::(field) {
          when (field.base.hasTraits(:Field.TRAIT.POINT_OF_NO_RETURN)) ::<= {
            windowEvent.queueMessage(
              text: "It may be difficult to return... "
            );
            windowEvent.queueAskBoolean(
              prompt:'Enter?',
              onChoice::(which) {
                if (which == true) {
                  field.visit();
                  field.travel();
                }
              }
            )
          }
          field.visit();              
          field.travel();
        }
        
        
        @:showOverworld ::{

          @enteredChoices;
          @islandOptions;
          @choiceActions;
          @:islandChoices = ::{   
          
            enteredChoices = true;
            windowEvent.queueChoices(
              leftWeight: 1,
              topWeight: 1,
              prompt: 'What next?',
              //renderable: island.map,
              canCancel : true,
              keep: true,
              jumpTag: 'FieldInteraction',
              onGetChoices ::{
                islandOptions = [
                  ...world.scenario.base.interactionsWalk->filter(by::(value) <- value.filter(island))
                ]
                @choices = ['Map'];
                choiceActions = [islandMap];

                foreach(islandOptions) ::(k, value) {
                  choices->push(:value.name);
                  choiceActions->push(::{
                    value.select(island);
                    if (!value.keepInteractionMenu && windowEvent.canJumpToTag(name:'FieldInteraction')) ::<= {
                      windowEvent.jumpToTag(name:'FieldInteraction', goBeforeTag:true, doResolveNext:true);
                    }              
                  })
                }       

                
                choices->push(value: 'Options');
                choiceActions->push(::{
                  @:options = [...world.scenario.base.interactionsOptions]->filter(by::(value) <- value.filter(island));
                  @:choices = [...options]->map(to::(value) <- value.name);

                  windowEvent.queueChoices(
                    leftWeight: 1,
                    topWeight: 1,
                    prompt: 'Options',
                    canCancel : true,
                    keep: true,
                    jumpTag: 'FieldInteractionOptions',
                    choices,
                    onChoice::(choice) {
                      when(choice == 0) empty;
                      options[choice-1].select(island);
                      if (!options[choice-1].keepInteractionMenu && windowEvent.canJumpToTag(name:'FieldInteractionOptions'))
                        windowEvent.jumpToTag(name:'FieldInteractionOptions', goBeforeTag:true, doResolveNext:true);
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



          @:islandMap ::{
            @choices;
            @choiceActions;
            @target;
            state.map.setPointer(
              x:(state.midmap.map.pointerX / Map.CHUNK_SIZE)->floor,
              y:(state.midmap.map.pointerY / Map.CHUNK_SIZE)->floor
            );
            windowEvent.queueCursorMove(
              leftWeight: 1,
              topWeight: 1,
              prompt: 'Map',
              canCancel: true,
              onMenu :: { 
                windowEvent.queueChoices(
                  canCancel: true,
                  leftWeight: 1,
                  topWeight : 1,
                  onGetChoices ::{
                    choices = [];
                    choiceActions = [];
                    @visitable = island.map.getNamedItemsUnderPointerRadius(radius:5);

                    if (visitable != empty) ::<= {
                      foreach(visitable)::(i, vis) {
                        choices->push(value:'Visit ' + vis.name); 
                        choiceActions->push(::{
                          visitField(:vis.data);                
                        });       
                      }
                    }
                    
                    foreach(islandOptions) ::(k, value) {
                      choices->push(:value.name);
                      choiceActions->push(::{
                        value.select(island);
                        if (!value.keepInteractionMenu && windowEvent.canJumpToTag(name:'FieldInteraction')) ::<= {
                          windowEvent.jumpToTag(name:'FieldInteraction', goBeforeTag:true, doResolveNext:true);
                        }              
                      })
                    }
                    
                    return choices;
                  }
                )
                

              },
              
              renderable : {
                render ::{
                  // animate

                  @:x = island.map.pointerX;
                  @:y = island.map.pointerY
                  when(target != empty && distance(x0:x, y0:y, x1:target.x, y1:target.y) > 0) ::<= {
                    @newX = target.x * 0.3 + 0.7 *x;
                    @newY = target.y * 0.3 + 0.7 *y;
                    if (distance(x0:newX, y0:newY, x1:target.x, y1:target.y) <= 3) {
                      newX = target.x;
                      newY = target.y;
                    }
                    island.map.setPointer(
                      x:newX->floor, 
                      y:newY->floor
                    );
                    island.map.render();
                    
                      
                    return windowEvent.RENDER_AGAIN;
                  }
                
                
                  @:hud = import(module:'core/graphics/hud.mt');
                  island.map.render();
                  hud.render(island);
                  when(underFoot == empty || underFoot->size == 0) empty;


                  
                  @:lines = [];
                  foreach(underFoot)::(i, arr) {


                    lines->push(value:arr.data.field.name);

                    //island.map.setPointer(
                    //  x: arr.x,
                    //  y: arr.y
                    //);
                  
                  }
                  
                  
                  
                  canvas.renderTextFrameGeneral(
                    title: 'Nearby:',
                    topWeight : 1,
                    leftWeight : 1,
                    lines
                  );
                }
              },
              onMove ::(choice) {
                @:x = island.map.pointerX
                @:y = island.map.pointerY

                @:possible = island.landmarks->filter(: 
                  match(choice) {
                    (windowEvent.CURSOR_ACTIONS.UP):
                      ::(value) <- value.y < y,
                    (windowEvent.CURSOR_ACTIONS.DOWN):
                      ::(value) <- value.y > y,
                    (windowEvent.CURSOR_ACTIONS.LEFT):
                      ::(value) <- value.x < x,
                    (windowEvent.CURSOR_ACTIONS.RIGHT):
                      ::(value) <- value.x > x
                  }
                )->filter(::(value) <- value.field.discovered);
                
                // TODO: wrap
                when(possible->size == 0) empty;
                @dist = 999999999;
                @closest;
                foreach(possible) ::(k, v) {
                  @d = distance(x0:x, y0:y, x1:v.x, y1:v.y);
                  when (d == 0) empty;
                  if (d < dist) {
                    closest = v;
                    dist = d;
                  }
                }
                
                target = closest
              }
            );     
          }
          
          islandChoices();   
        }
        
        state.map.unobscureRadius(x:state.map.pointerX, y:state.map.pointerY, radius:5);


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
                if (onLoad != empty) onLoad(field:this.midmap);
                this.midmap.map.render();
              }
            }
          )
        else
          if (onLoad != empty) onLoad(field:this.midmap);


        windowEvent.queueCursorMove(
          leftWeight: 1,
          topWeight: 1,
          jumpTag,
          prompt: 'Traveling...',
          onMenu :: {
            showOverworld()
          },
          
          renderable : {
            render ::{
              if (onReady != empty) {
                onReady();
                onReady = empty;
              } 
              state.midmap.map.render();
              hud.render(island);
              when(underFoot == empty || underFoot->size == 0) empty;


              
              @:lines = [];
              foreach(underFoot)::(i, arr) {


                lines->push(value:arr.data.field.name);

                //island.map.setPointer(
                //  x: arr.x,
                //  y: arr.y
                //);
              
              }
              
              
              
              canvas.renderTextFrameGeneral(
                title: 'Nearby:',
                topWeight : 1,
                leftWeight : 1,
                lines
              );

            }
          },
          onMove ::(choice) {
            @x = if (choice == windowEvent.CURSOR_ACTIONS.RIGHT) 1 else if (choice == windowEvent.CURSOR_ACTIONS.LEFT) -1 else 0
            @y = if (choice == windowEvent.CURSOR_ACTIONS.DOWN)  1 else if (choice == windowEvent.CURSOR_ACTIONS.UP)   -1 else 0

            //if (state.midmap.current.field.map.isWalled(x, y

            state.midmap.map.movePointerAdjacent(x, y);

            @:xNext = (state.midmap.map.pointerX / Map.CHUNK_SIZE)->floor
            @:yNext = (state.midmap.map.pointerY / Map.CHUNK_SIZE)->floor

            
            if (x != xNext || y != yNext)
              state.map.unobscureRadius(x:xNext, y:yNext, radius:5);

            state.midmap.step();


            state.map.setPointer(
              x:(state.midmap.map.pointerX / Map.CHUNK_SIZE)->floor,
              y:(state.midmap.map.pointerY / Map.CHUNK_SIZE)->floor
            );
            underFoot = island.map.getNamedItemsUnderPointerRadius(radius:5);
            
            foreach(underFoot)::(i, arr) {
              arr.data.field.discover();
              island.map.discover(data:arr.data);                      
            }


          }
        );
        
      
      }
    }
    

  }
);

return Island;
