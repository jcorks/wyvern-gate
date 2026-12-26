@:Database = import(module:'core/data/database.mt');
@:LoadableClass = import(module:'core/data/loadableclass.mt');
@:State = import(module:'core/data/state.mt');
@:class = import(module:'Matte.Core.Class');
@:databaseItemMutatorClass = import(module:'core/data/databaseitemmutatorclass.mt');
@:random = import(module:'core/random.mt');
@:Encounter = import(module:'base/event/field/encounter.mt');
@:Inventory = import(module:'base/item/inventory.mt');
@:Item = import(module:'base/item.mt');
@:Entity = import(module:'base/entity.mt');
@:windowEvent = import(module:'core/windowevent.mt');
@:world = import(module:'base/world.mt');
@:Field = import(:'base/map/field.mt');

@:KIND = {
  HOSTILE : 1,
  PEACEFUL : 2,
  NEUTRAL : 3
}

@:TRAIT = {
  // ignored from random quota lists
  SPECIAL : 1
}


@:reset ::{
FieldEvent.database.newEntry(
  data : {
    id: 'base:item-specter',
    kind : KIND.HOSTILE,
    rarity : 100,
    tier : 0,
    traits : TRAIT.SPECIAL,
    
    events : {
      onStartup ::(self) {
        self.data = Encounter.new(
          parent: self,
          symbol : 'x',
          speciesID : 'base:wyvern-specter',
          professionID : 'base:wyvern-specter',
          
          // max encounters RLLY hig bc they get "destroyed" when 
          // theyre too close (this is to maximize coverage / spread of the 
          // specters so that its harder for the player to avoid)
          maxEncounters : if (self.field.floor == 0 || self.field.floor%3 != 0) 0 else 99999999,
          maxSimultaneousEncounters : 3,
          membersPerTeam : if (self.field.island.tier > 2 && random.try(percentSuccess:35)) 2 else 1,
          townsfolk: false,
          name : 'the Wyvern Specter',
          
          upkeepTasks : [
            'base:specter'
          ],
          
          forceDrop : Inventory.new(
            items : [
              Item.new(base:Item.database.find(:'base:life-crystal'))
            ]
          ),
          
          enterPhrases : [
            'Something\'s off... It\'s not safe here.',
            'Do you feel that? Something... different... is here.',
          ]
        )
      
      },
    
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);

FieldEvent.database.newEntry(
  data : {
    id: 'base:dungeon-encounters',
    kind : KIND.HOSTILE,
    rarity : 100,
    tier : 0,
    traits : 0,

    
    events : {
      onStartup ::(self) {
        self.data = if (random.try(percentSuccess:10)) 
          Encounter.new(
          parent: self,
            symbol : '*',
            
            maxEncounters : if (self.field.floor == 0) 0 else 10,
            maxSimultaneousEncounters : 5,
            membersPerTeam : if (self.field.island.tier > 2 && random.try(percentSuccess:35)) 2 else 1,
            townsfolk: true,
            
            
            upkeepTasks : [
              'base:dungeonencounters-roam',
              'base:aggressive',
              'base:exit'
            ],
            
            deathTasks : [
              'base:to-body'
            ],
            
            enterPhrases : [
              'There seems to be a lot of commotion around on this floor...',
              'What? It sounds like a large battle nearby...'
            ]
          )
        else 
          Encounter.new(
          parent: self,
            symbol : '*',
            
            maxEncounters : if (self.field.floor == 0) 0 else 2,
            maxSimultaneousEncounters : random.integer(from:1, to:2),
            membersPerTeam : if (self.field.island.tier > 2 && random.try(percentSuccess:35)) 2 else 1,
            townsfolk: true,
            
            
            upkeepTasks : [
              'base:dungeonencounters-roam',
              'base:aggressive',
              'base:exit'
            ],
            
            deathTasks : [
              'base:to-body'
            ],
            
            enterPhrases : [
              'Are those foosteps? Be careful.',
              'Hmm. Footsteps nearby.',
              'What? Footsteps?'
            ]
          );        
        
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);

FieldEvent.database.newEntry(
  data : {
    id: 'base:the-beast',
    kind : KIND.HOSTILE,
    tier : 1,
    rarity : 100,
    traits : 0,

    
    events : {      
      onStartup::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Dungeon Beast',
          symbol : 'B',
          speciesID : 'base:beast',
          professionID : 'base:beast',
          maxEncounters : if (self.field.floor == 0) 0 else 1,
          maxSimultaneousEncounters : 1,
          membersPerTeam : 1,
          townsfolk: false,
          
          
          upkeepTasks : [
            'base:thebeast-roam',
            'base:aggressive',
          ],
          
          deathTasks : [
            'base:to-body'
          ],

          
          enterPhrases : [
            'That was definitely a roar or snarl just now. Something\'s near.',
            'Something heavy is stomping nearby.',
          ]
        )
      },

      onStep ::(self) {
        self.data.step();
      },
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);


FieldEvent.database.newEntry(
  data : {
    id: 'base:flaming-skull',
    kind : KIND.HOSTILE,
    tier : 1,
    rarity : 100,
    traits : 0,

    events : {
      onStartup::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Flaming Skull',
          symbol : '@',
          speciesID : 'base:flaming-skull',
          professionID : 'base:flaming-skull',
          maxEncounters : if (self.field.floor == 0) 0 else 2,
          maxSimultaneousEncounters : if (random.try(percentSuccess:20)) 2 else 1,
          membersPerTeam : 1,
          townsfolk: false,
          
          
          upkeepTasks : [
            'base:thebeast-roam',
            'base:aggressive',
            'base:flamingskull-particle'
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);



FieldEvent.database.newEntry(
  data : {
    id: 'base:gnome',
    kind : KIND.HOSTILE,
    tier : 1,
    rarity : 100,
    traits : 0,

    events : {
      onStartup ::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Gnome',
          symbol : 'g',
          speciesID : 'base:gnome',
          professionID : 'base:gnome',
          maxEncounters : if (self.field.floor == 0) 0 else 2,
          maxSimultaneousEncounters : if (random.try(percentSuccess:20)) 2 else 1,
          membersPerTeam : 1,
          townsfolk: false,
          
          
          upkeepTasks : [
            'base:dungeonencounters-roam',
            'base:aggressive',
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);


FieldEvent.database.newEntry(
  data : {
    id: 'base:skeleton',
    kind : KIND.HOSTILE,
    tier : 0,
    rarity : 100,
    traits : 0,

    events : {
      onStartup ::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Skeleton',
          symbol : '#',
          speciesID : 'base:skeleton',
          professionID : 'base:skeleton',
          maxEncounters : if (self.field.floor == 0) 0 else 2,
          maxSimultaneousEncounters : if (random.try(percentSuccess:40)) 2 else 1,
          membersPerTeam : 1,
          townsfolk: false,
          
          
          upkeepTasks : [
            'base:dungeonencounters-roam',
            'base:aggressive',
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);

FieldEvent.database.newEntry(
  data : {
    id: 'base:the-mirror',
    kind : KIND.HOSTILE,
    tier : 3,
    rarity : 100,
    traits : 0,

    events : {
      onStartup ::(self) {
        @:world = import(module:'base/world.mt');

        self.data = Encounter.new(
          parent: self,
          name : 'the Mirror',
          symbol : 'Ø',
          teamArchetype : world.party.members->map(::(value) {
            @:state = value.save();
            state.name = state.name + ' (clone)';
            return Entity.new(parent: self, state)
          }),
          maxEncounters : if (self.field.floor == 0) 0 else 1,
          maxSimultaneousEncounters : 1,
          townsfolk: false,
          forceDrop : Inventory.new(
            items : [
              Item.new(base:Item.database.find(:'base:life-crystal'))
            ]
          ),

          upkeepTasks : [
            'base:dungeonencounters-roam',
            'base:aggressive',
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);


FieldEvent.database.newEntry(
  data : {
    id: 'base:golden-automaton',
    tier : 1,
    rarity : 100,
    kind : KIND.HOSTILE,
    traits : 0,

    events : {
      onStartup ::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Golden Automaton',
          symbol : '$',
          speciesID : 'base:golden-automaton',
          professionID : 'base:golden-automaton',
          maxEncounters : if (self.field.floor == 0) 0 else 1,
          maxSimultaneousEncounters : 1,
          membersPerTeam : 1,
          townsfolk: false,
          
          forceDrop : Inventory.new(
            gold: 900 + (random.number()*200)->floor
          ),
          
          upkeepTasks : [
            'base:aggressive-slow',
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);

FieldEvent.database.newEntry(
  data : {
    id: 'base:gold-slime',
    tier : 0,
    rarity : 1000,
    kind : KIND.HOSTILE,
    traits : 0,

    events : {
      onStartup ::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Gold Slime',
          symbol : 's',
          speciesID : 'base:gold-slime',
          professionID : 'base:gold-slime',
          maxEncounters : if (self.field.floor == 0) 0 else 1,
          maxSimultaneousEncounters : 1,
          membersPerTeam : 1,
          townsfolk: false,
          
          forceDrop : Inventory.new(
            items : [
              Item.new(
                base : Item.database.getRandomFiltered(::(value) <- 
                  value.hasTraits(:Item.TRAIT.CAN_BE_APPRAISED)
                ),
                forceNeedsAppraisal : true 
              )
            ]
          ),
          
          upkeepTasks : [
            'base:exit',
            'base:defensive',
            'base:dungeonencounters-roam',
            'base:goldslime-particle'
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);


FieldEvent.database.newEntry(
  data : {
    id: 'base:creature-encounters',
    tier : 0,
    rarity : 100,
    kind : KIND.HOSTILE,
    traits : 0,

    events : {
      onStartup ::(self) {
        self.data = Encounter.new(
          parent: self,
          symbol : '{',
          teamArchetype : [self.field.island.newHostileCreature()],
          maxEncounters : if (self.field.floor == 0) 0 else 1,
          maxSimultaneousEncounters : 1,
          townsfolk: false,
          
          upkeepTasks : [
            'base:dungeonencounters-roam',
            'base:aggressive',
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);

FieldEvent.database.newEntry(
  data : {
    id: 'base:mimic',
    kind : KIND.HOSTILE,
    tier : 1,
    rarity : 100,
    traits : 0,

    events : {
      onStartup ::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Mimic',
          symbol : '\\',
          speciesID : 'base:mimic',
          professionID : 'base:mimic',
          maxEncounters : if (self.field.floor == 0) 0 else 1,
          maxSimultaneousEncounters : 1,
          ignorePlacement : true,
          townsfolk: false,
          
          upkeepTasks : [
            'base:mimic-place-stairs'
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(data) {
      return data.isActive()
    }
  }
);



FieldEvent.database.newEntry(
  data : {
    id: 'base:slimequeen',
    kind : KIND.HOSTILE,
    tier : 0,
    rarity : 200,
    traits : 0,

    events : {
      onStartup ::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Slime Queen',
          symbol : 'O',
          speciesID : 'base:slimequeen',
          professionID : 'base:slimequeen',
          maxEncounters : if (self.field.floor == 0) 0 else 1,
          maxSimultaneousEncounters : 1,
          townsfolk: false,
          
          upkeepTasks : [
            'base:thebeast-roam',
            'base:aggressive',
            'base:slime-queen-make-slimelings',
          ],
          
          friendSpecies : [
            'base:slimeling',
            'base:slimequeen'
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);




FieldEvent.database.newEntry(
  data : {
    id: 'base:cave-bat',
    rarity : 100,
    kind : KIND.HOSTILE,
    tier : 0,
    traits : 0,


    events : {
      onStartup ::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Cave Bat',
          symbol : 'b',
          speciesID : 'base:cave-bat',
          professionID : 'base:cave-bat',
          maxEncounters : if (self.field.floor == 0) 0 else 2,
          maxSimultaneousEncounters : 2,
          townsfolk: false,
          
          upkeepTasks : [
            'base:thebeast-roam',
            'base:aggressive',
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);


FieldEvent.database.newEntry(
  data : {
    id: 'base:the-snakesiren',
    rarity : 200,
    kind : KIND.HOSTILE,
    tier : 2,
    traits : 0,

    events : {
      onStartup ::(self) {
        // dud
        when(random.try(percentSuccess:70)) empty
        self.data = Encounter.new(
          parent: self,
          name : 'the Snake Siren',
          symbol : 'S',
          speciesID : 'base:snake-siren',
          professionID : 'base:snake-siren',
          maxEncounters : if (self.field.floor == 0) 0 else 1,
          maxSimultaneousEncounters : 1,
          townsfolk: false,
          
          upkeepTasks : [
            'base:thebeast-roam',
            'base:aggressive',
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        when(self.data == empty) empty;
        self.data.step();
      }
    },
    
    isActive ::(self) {
      when(self.data == empty) empty;
      return self.data.isActive()
    }
  }
);


FieldEvent.database.newEntry(
  data : {
    id: 'base:shadowling',
    rarity : 100,
    kind : KIND.HOSTILE,
    tier : 0,
    traits : 0,


    events : {
      onStartup ::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Shadowling',
          symbol : '.',
          speciesID : 'base:shadowling',
          professionID : 'base:shadowling',
          maxEncounters : if (self.field.floor == 0) 0 else 2,
          maxSimultaneousEncounters : 2,
          townsfolk: false,
          
          upkeepTasks : [
            'base:thebeast-roam',
            'base:aggressive',
            'base:shadow'
          ],
          
          enterPhrases : [
            'Your mind feels fuzzy.'
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);


FieldEvent.database.newEntry(
  data : {
    id: 'base:mobile-mushroom',
    rarity : 100,
    kind : KIND.HOSTILE,
    tier : 0,
    traits : 0,


    events : {
      onStartup::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Mobile Mushroom',
          symbol : 't',
          speciesID : 'base:mobile-mushroom',
          professionID : 'base:mobile-mushroom',
          maxEncounters : if (self.field.floor == 0) 0 else 2,
          maxSimultaneousEncounters : 2,
          townsfolk: false,
          
          upkeepTasks : [
            'base:thebeast-roam',
            'base:aggressive'
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);

FieldEvent.database.newEntry(
  data : {
    id: 'base:giant-flea',
    rarity : 100,
    kind : KIND.HOSTILE,
    tier : 1,
    traits : 0,

    events : {
      onStartup::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Giant Flea',
          symbol : 'f',
          speciesID : 'base:giant-flea',
          professionID : 'base:giant-flea',
          maxEncounters : if (self.field.floor == 0) 0 else 2,
          maxSimultaneousEncounters : 2,
          townsfolk: false,
          
          upkeepTasks : [
            'base:dungeonencounters-roam',
            'base:aggressive'
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);

FieldEvent.database.newEntry(
  data : {
    id: 'base:monolith',
    rarity : 100,
    kind : KIND.HOSTILE,
    tier : 1,
    traits : 0,

    events : {
      onStartup::(self) {
        self.data = Encounter.new(
          parent: self,
          name : 'the Monolith',
          symbol : ']',
          speciesID : 'base:monolith',
          professionID : 'base:monolith',
          maxEncounters : if (self.field.floor == 0) 0 else 1,
          maxSimultaneousEncounters : 1,
          townsfolk: false,
          
          upkeepTasks : [
            'base:thebeast-roam',
            'base:aggressive'
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )      
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);


FieldEvent.database.newEntry(
  data : {
    id: 'base:chair',
    rarity : 800,
    kind : KIND.HOSTILE,
    tier : 2,
    traits : 0,


    events : {
      onStartup::(self) {
        Encounter.new(
          parent: self,
          name : 'the Chair',
          symbol : 'n',
          speciesID : 'base:wyvern-specter',
          professionID : 'base:wyvern-specter',
          maxEncounters : if (self.field.floor == 0) 0 else 1,
          maxSimultaneousEncounters : random.integer(from:1, to:1),
          townsfolk: false,
          
          upkeepTasks : [
            'base:aggressive-no-party'
          ],
          
          deathTasks : [
            'base:to-body'
          ]
        )
      },
      onStep ::(self) {
        self.data.step();
      }
    },
    
    isActive ::(self) {
      return self.data.isActive()
    }
  }
);


FieldEvent.database.newEntry(
  data : {
    id: 'base:funny-tiles',
    kind : KIND.HOSTILE ,
    tier : 0,
    rarity : 100,
    traits : 0,


    events : {
      onStartup::(self) {
        when(random.try(percentSuccess:85)) empty;
      
        @:field = self.field;
        @:map = self.field.map;
        @:area = map.getRandomArea();
        @:blastRadius = random.integer(from:3, to:6);
        @:isBenign = random.flipCoin();
        
        @:distance = import(:'core/distance.mt');
        @:Location = import(module:'base/map/location.mt');
        
        
        for(area.x + area.width/2 - blastRadius/2, area.x + area.width/2 + blastRadius/2) ::(x) {
          for(area.y + area.height/2 - blastRadius/2, area.y + area.height/2 + blastRadius/2) ::(y) {
            if (distance(x0:x, y0:y, x1:area.x + area.width/2, y1:area.y + area.height/2) < blastRadius) ::<= {
              @:items = map.itemsAt(x:x, y:y) 
              if (items == empty) 
                field.addLocation(
                  location : Location.new(
                    field: field,
                    base: Location.database.find(id:
                      if (isBenign)
                        'base:water-tile'
                      else 
                        'base:poison-tile'
                    ),
                    x,
                    y
                  )
                )
            }
          }
        }
        
      }
    },
    
    isActive ::(self) {
      return false;
    }
  }
);


FieldEvent.database.newEntry(
  data : {
    id: 'base:dark-tree',
    kind : KIND.HOSTILE ,
    tier : 0,
    rarity : 400,
    traits : 0,


    events : {
      onStartup ::(self) {
        @:field = self.field;
        @:map = self.field.map;
        @:Location = import(module:'base/map/location.mt');
      
        for(0, random.integer(from:3, to:5)) ::(i) {
          @:area = map.getRandomEmptyArea();
          when(area.isOccupied) empty;
          field.addLocation(
            location : Location.new(
              field: field,
              base: Location.database.find(id:
                'base:dark-tree'
              ),
              x:area.x + (area.width/2)->floor,
              y:area.y + (area.height/2)->floor
            )
          )
          area.occupy();
        }
      }
    },
    
    isActive ::(self) {
      return false;
    }
  }
);

FieldEvent.database.newEntry(
  data : {
    id: 'base:quest-bounty',
    rarity : 100,
    traits : TRAIT.SPECIAL,
    kind : KIND.HOSTILE,
    tier : 0,

    events : {  
      onStartup ::(self) {
        self.enterRadius = 14
      },
      
      onEnter ::(self) {
        @:field = self.field;
        when (self.data.outlaw.isIncapacitated()) empty

        @:phrases = [
          '"Well well well... Look who stumbled into our territory. Heh, gettem!"',
          '"Look everyone, we got ourselves an intruder! Let\'s show em some hospitality..."',
          '"Hey buddy, you look a little lost... Let\'s help em\' out gang!"'
        ];
        
        windowEvent.queueMessage(
          speaker: self.data.outlaw.name,
          text: random.pickArrayItem(:phrases)
        );
        
        // funny interference sometimes
        @bountyHunter = if(random.try(percentSuccess:10)) ::<= {
          windowEvent.queueMessage(
            speaker: self.data.outlaw.name,
            text: '"..Wait... huh? Who are YOU supposed to be?"'
          );
        
          @:ent = world.island.newInhabitant();
          for(ent.level, (self.data.outlaw.level*1.1)->ceil) ::(i) {
            ent.autoLevel();
          }

          @:Item = import(module:'base/item.mt');
          @:Entity = import(module:'base/entity.mt');
          
          ent.name = 'the ' + ent.species.name + ' Bounty Hunter';
          if (ent.getEquipped(:Entity.EQUIP_SLOTS.HAND_LR).base.id == 'base:none') ::<= {
            // add a weapon
            @:wep = Item.database.getRandomFiltered(
              filter:::(value) <-
                value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
                value.traits & Item.TRAIT.WEAPON
            );
              
            ent.equip(
              slot:Entity.EQUIP_SLOTS.HAND_LR, 
              item:Item.new(
                base:wep
              ), 
              inventory:ent.inventory, 
              silent:true
            );
          }

          windowEvent.queueMessage(
            speaker: ent.name,
            text: '"Hey, hands off the merchandise! This bounty is mine, don\'t interfere!"'
          );
          return ent;
        } else empty;
        
        world.battle.start(
          party: world.party,              
          allies: world.party.members,
          enemies: [
            self.data.outlaw,
            self.data.henchman1,
            self.data.henchman2            
          ],
          others : if (bountyHunter) [
            [bountyHunter]
          ] else empty,
          field: {},
          onEnd::(result) {
            @:instance = import(module:'base/instance.mt');
            if (!world.battle.partyWon()) 
              instance.gameOver(reason:'The party was wiped out.')
            else
              windowEvent.queueMessage(
                speaker : world.party.members[0].name,
                text: 'That should do it for the quest...'
              )
          }
        );
        

      } 
    },
    
    isActive ::(self) {
      return true
    }
  }
);
}

@:distance = import(module:'core/distance.mt');


// essentially an opaque wrapper for custom per-step 
// controllers of fields.
@:FieldEvent = databaseItemMutatorClass.create(
  name : 'Wyvern.FieldEvent',
  
  statics : {
    KIND : {get ::<- KIND},
    TRAIT : {get ::<- TRAIT}
  },
  items : {
    data : empty, // maintained  
    
    // position on the map
    x : 0,
    y : 0,
    
    // activation distance 
    enterRadius : 0,
    
    // whether the player has entered the radius.
    // only ever fired if enterRadius is above 0
    isEntered : false,
  },
  
  database : Database.new(
    name:'Wyvern.FieldEvent.Base',
    attributes : {
      id : String,
      rarity: Number,
      tier : Number,
      kind : Number,
      events : Object,
      isActive : Function,
      traits : Number
    },
    reset,
    knownEvents : [
      'onStartup',
      'onStep',
      'onEnter',
      'onLeave',
      'onFieldLeave',
      'onFieldEnter',
      'onIncrementTime'
    ]
  ),
  
  define::(this, state) {
    
    @field_;
        
    this.interface = {
      initialize ::(parent) {
        field_ = parent => Field.type;
      },
            
      defaultLoad ::(base, x, y) {
        if (x != empty)
          state.x = x;
        if (y != empty)
          state.y = y;
        state.base = base;
        state.data = {};
        base.emit(event: 'onStartup', self: this);
      },
      
      base: {
        get ::<- state.base
      },
      
      x : {
        get ::<- state.x,
        set ::(value) <- state.x = value
      },

      y : {
        get ::<- state.y,
        set ::(value) <- state.y = value
      },
      
      field : {
        get ::<- field_
      },
      
      enterRadius : {
        get ::<- state.enterRadius,
        set ::(value) <- state.enterRadius = value
      },
      
      fieldEntered  ::<- state.base.emit(event:'onFieldEnter', self:this),
      fieldLeft     ::<- state.base.emit(event:'onFieldLeave', self:this),
      incrementTime ::<- state.base.emit(event:'onIncrementTime', self:this),
      
      step::{
        state.base.emit(event:'onStep',
          self:this
        )
        
        if (state.enterRadius > 0) {
          @:dist = distance(
            x0:field_.map.pointerX,
            y0:field_.map.pointerY,
            x1:state.x,
            y1:state.y
          );
          
          if (state.isEntered && dist > state.enterRadius) {
            state.isEntered = false;
            state.base.emit(event:'onLeave', self:this)
          } else if (state.isEntered == false && dist < state.enterRadius) {
            state.isEntered = true;
            state.base.emit(event:'onEnter', self:this)          
          }
        }
      },

      
      data : {
        get ::<- state.data,
        set ::(value) <- state.data = value
      },

      
      isActive ::{
        return state.base.isActive(:this);
      }
    }
  }
);


return FieldEvent;
