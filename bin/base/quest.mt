@:Database = import(module:'core/data/database.mt');
@:LoadableClass = import(module:'core/data/loadableclass.mt');
@:State = import(module:'core/data/state.mt');
@:class = import(module:'Matte.Core.Class');
@:databaseItemMutatorClass = import(module:'core/data/databaseitemmutatorclass.mt');
@:Item = import(module:'base/item.mt');
@:random = import(module:'core/random.mt');
@:canvas = import(module:'core/graphics/canvas.mt');
@:windowEvent = import(module:'core/windowevent.mt');
@:g = import(:'base/util/g.mt');
@:Location = import(module:'base/map/location.mt');
@:world = import(module:'base/world.mt');
@:Landmark = import(:'base/map/landmark.mt');
@:Map = import(:'core/map.mt');

// Determines the difficulty of the mission
@:RANK = {
  NONE : -1,
  E  : 0,
  D  : 1,
  C  : 2,
  B  : 3,
  A  : 4,
  S  : 5,
  SS : 6,
  X  : 7
}

@:RANK2NAME = [
  'E',
  'D',
  'C',
  'B',
  'A',
  'S',
  'SS',
  'X'
]

// temporary for quest display. Overwritten every time
@framebuffer

@:TRAIT = {
  // if present, the quest has its reward replaced with ???
  HIDDEN_REWARD : 1,
  SPECIAL : 2,
}

@:reset ::{
Quest.database.newEntry(
  data : {
    id : 'base:fetch-quest-personal',
    traits : TRAIT.HIDDEN_REWARD |
             TRAIT.SPECIAL,
    descriptions : [
      'I was in a forest cave and I lost my %1! Please help!',
      'I was scared by some creatures in the cave by the forest and dropped my %1! Please retrieve it.',
      'A while back, I dropped my %1 in the cave by the forest. I\'d like you to get it back for me.',
      'I need my %1! Please go to the forest cave to get it!'
    ],
    
    events : {
      
      onCreate ::(issuer, quest) {
        quest.name = issuer.name + '\'s Item';
        quest.data.item = Item.new(
          base:Item.database.getRandomFiltered(
            filter:::(value) <- value.hasNoTrait(:Item.TRAIT.UNIQUE)
          ),
          rngEnchantHint:true, 
          forceEnchant:true
        )
        
        quest.description = quest.description->replace(key:'%1', with : quest.data.item.name);
      },

      onAccept ::(island, quest, issuer) {
        @:Field = import(:'base/map/field.mt');
        @:pos = island.getAPosition();
        @:FieldEvent = import(module:'base/event/field.mt');

        @:landmark = random.pickArrayItem(:island.landmarks);
        landmark.field.loadContent();
        @:field = landmark.field
        
        @:loc = field.getRandomEmptyPosition();
        
        @:item = Location.new(
          field: field,
          base: Location.database.find(:'base:lost-item-hostile')
        );
        
        // skip battle for peaceful locations
        // would be kind of alarming if a fight broke out in-town
        // since peaceful areas are meant to be restful
        
        if (field.base.eventPreference != FieldEvent.KIND.HOSTILE)
          item.data.alreadyWon = true
        
        field.addLocation(
          location:item,
          x : loc.x,
          y : loc.y
        );
        
        item.inventory.add(:quest.data.item);
        quest.data.itemID = quest.data.item.worldID; // only one copy of an item can exist when saving.
        quest.data.fieldID = field.worldID;
        quest.data.itemName = quest.data.item.name;
        quest.data.item = empty;
        
        quest.markPosition(
          x: landmark.x * Map.CHUNK_SIZE,
          y: landmark.y * Map.CHUNK_SIZE,
          originX : island.midmap.map.pointerX,
          originY : island.midmap.map.pointerY,
          field: field
        );
        
        windowEvent.queueMessage(
          speaker: issuer.name,
          text : '"Thank you so much. Please come back when you\'ve found it!"'
        );      

        windowEvent.queueMessage(
          text : 'The probable location was marked on the island map.'
        );      
      },
      
      onTurnIn ::(quest, issuer) {
        windowEvent.queueMessage(
          speaker: issuer.name,
          text: '"Oh excellent! You found the ' + quest.data.itemName + '! Thank you so much!"'
        );

        windowEvent.queueMessage(
          text: 'The party handed over the ' + quest.data.itemName + '.'
        );

        world.party.getItem(condition::(value) <- value.worldID == quest.data.itemID, remove:true);

        windowEvent.queueMessage(
          speaker: issuer.name,
          text: '"Here, I would like you to have this."'
        );
      },
      onFinish ::(quest, issuer) {
        //world.island.removeField(:world.island.fields->filter(::(value) <- value.worldID == quest.data.fieldID)[0]);
      }


    },
  
    // Whether the quest is complete and able to be taken back 
    // for the reward.
    isComplete ::(quest, party) {
      return party.getItem(condition::(value) <- value.worldID == quest.data.itemID) != empty;
    },
    
    dependsOn : []
  }
);




Quest.database.newEntry(
  data : {
    id : 'base:bounty',
    traits : 0,
    descriptions : [
      'The outlaw "%1" is hiding in a known location. Deal with them, dead or alive.',
      'Help! "%1" has been terrorizing us! Please deal with them.',
      '"%1" is responsible for various murders. We need justice!',
      '"%1" knows no bounds to their treachery. Please bring them to justice.'
    ],
    events : {
      onCreate ::(issuer, quest) {
        
        // add a proximity "sensor"
        //@:mapent = world.island.midmap.mapEntityController.add(
          
        //);
        @:badQualifiers = [
          'Wicked',
          'Unscrupulous',
          'Terrible',
          'Sly',
          'Crooked',
          'Ruthless',
          'Sinister',
          'Scandalous',
          'Gnarled',
          'Devious',
          'Duplicitous',
          'Wily',
          'Insidious',
          'Nasty',
          'Vicious',
          'Vile',
          'Deplorable',
          'Egregious',
          'Heinous',
          'Abhorrent',
          'Atrocious',
          'Vicious',
          'Accursed',
          'Horrendous',
          'Dreadful',
          'Horrid',
          'Awful',
          'Foul',
          'Rotten',
          'Beastly',
          'Unnatural',
          'Appaling',
          'Hideous',
          'Bad',
          'Horrible',
          'Detestable',
          'Cruel',
          'Gruesome',
          'Wretched' // <- thanks Nido
        ];

        quest.setReward(g:(quest.rewardG * 5 / 50)->floor * 50);

        quest.data.outlawName = import(:'base/namegen.mt').person() + ' the ' + random.pickArrayItem(:badQualifiers)
        @:Item = import(module:'base/item.mt');
        @:Entity = import(module:'base/entity.mt');
        quest.name = 'BOUNTY! (' + RANK2NAME[quest.rank] + ' Rank)';
        quest.description = quest.description->replace(key:'%1', with :quest.data.outlawName);
        
      },

      onAccept ::(island, quest, issuer) {
        @:Entity = import(module:'base/entity.mt');
        @:Field = import(:'base/map/field.mt');

        @:outlaw = world.island.newInhabitant();
        outlaw.name = quest.data.outlawName

        @:henchman1 = world.island.newInhabitant();
        henchman1.name = 'Lackey 1';

        @:henchman2 = world.island.newInhabitant();
        henchman2.name = 'Lackey 2';

        for(0, quest.rank*2) ::(i) {
          outlaw.autoLevel();
        }

        for(0, quest.rank) ::(i) {
          henchman1.autoLevel();
          henchman2.autoLevel();
        }
        
        foreach([outlaw, henchman1, henchman2]) ::(k, entity) {
          if (entity.getEquipped(:Entity.EQUIP_SLOTS.HAND_LR).base.id == 'base:none') ::<= {
            // add a weapon
            @:wep = Item.database.find(:'base:dagger')
              
            entity.equip(
              slot:Entity.EQUIP_SLOTS.HAND_LR, 
              item:Item.new(
                base:wep
              ), 
              inventory:entity.inventory, 
              silent:true
            );
          }
        }

  
        @:pos = quest.getIslandOverworldLocation();        
        quest.markPosition(
          x: pos.x * Map.CHUNK_SIZE + (Map.CHUNK_SIZE/2)->floor,
          y: pos.y * Map.CHUNK_SIZE + (Map.CHUNK_SIZE/2)->floor,
          originX : island.midmap.map.pointerX,
          originY : island.midmap.map.pointerY
        );

        
        quest.data.henchman1 = henchman1;
        quest.data.henchman2 = henchman2;
        quest.data.outlaw = outlaw;


        
        /*
        @:pos = island.getAPosition();
        @:landmark = Landmark.new(
          island : island,
          base: Landmark.database.find(:'base:forest-generic')
        );
        island.addLandmark(
          landmark,
          x : pos.x,
          y : pos.y
        );  
        @:field = landmark.field;
        @:loc = field.getRandomEmptyPosition();
        
        @:item = Location.new(
          field: field,
          x : loc.x,
          y : loc.y,
          base: Location.database.find(:'base:small-chest')
        );
        field.addLocation(location:item);
        
        quest.data.fieldID = field.worldID;
        */
      },
      
      onStep ::(quest, field, island) {
        when (field.worldID != quest.data.fieldID ||
            quest.data.outlaw.isIncapacitated()) empty

        @:phrases = [
          '"Well well well... Look who stumbled into our territory. Heh, gettem!"',
          '"Look everyone, we got ourselves an intruder! Let\'s show em some hospitality..."',
          '"Hey buddy, you look a little lost... Let\'s help em\' out gang!"'
        ];
        
        windowEvent.queueMessage(
          speaker: quest.data.outlaw.name,
          text: random.pickArrayItem(:phrases)
        );
        
        // funny interference sometimes
        @bountyHunter = if(random.try(percentSuccess:10)) ::<= {
          windowEvent.queueMessage(
            speaker: quest.data.outlaw.name,
            text: '"..Wait... huh? Who are YOU supposed to be?"'
          );
        
          @:ent = world.island.newInhabitant();
          for(0, quest.rank*2) ::(i) {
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
            quest.data.outlaw,
            quest.data.henchman1,
            quest.data.henchman2            
          ],
          field: {},
          onEnd::(result) {
            @:instance = import(module:'base/instance.mt');
            if (!world.battle.partyWon()) 
              instance.gameOver(reason:'The party was wiped out.');
          }
        );
        
        if (bountyHunter) ::<= {
          world.battle.join(group:[bountyHunter]);
        }

      },
      
      onFinish ::(quest, issuer) {
        world.island.removeField(:world.island.fields->filter(::(value) <- value.worldID == quest.data.fieldID)[0]);
      }
    },

  
    // Whether the quest is complete and able to be taken back 
    // for the reward.
    isComplete ::(quest, party) {
      return quest.data.outlaw.isIncapacitated();
    },
    
    dependsOn : []
  }
);



}





@:generateDefaultReward::(state) {
  match(state.rank) {  
    (RANK.E, RANK.NONE): ::<= {
      state.rewardG = random.integer(from:20, to:70);
      if (random.try(percentSuccess:40)) ::<= {
        state.rewardItems = [
          Item.new(
            base:Item.database.getRandomFiltered(
              filter:::(value) <- 
                value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
                value.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS)
                && value.tier <= 1
            ),
            rngEnchantHint:true, 
            forceEnchant:true
          )
        ]
      } else {
        state.rewardItems = [
          Item.new(
            base:Item.database.find(:"base:inlet-gem"),
            forceNeedsAppraisal : false
          )
        ]
      
      }
    },
    
    (RANK.D): ::<= {
      state.rewardG = random.integer(from:70, to:150);
      if (random.try(percentSuccess:80)) ::<= {
        state.rewardItems = [
          Item.new(
            base:Item.database.getRandomFiltered(
              filter:::(value) <- 
                value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
                value.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS)
                && value.tier <= 1
            ),
            rngEnchantHint:true, 
            forceEnchant:true
          )
        ]
      }
      
      if (random.try(percentSuccess:50)) ::<= {
        state.rewardItems->push(:
          Item.new(
            base:Item.database.getRandomFiltered(
              filter:::(value) <- 
                value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
                value.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS)
                && value.tier <= 2
            ),
            rngEnchantHint:true, 
            forceEnchant:true
          )
        );
      }      
    },


    (RANK.C): ::<= {
      state.rewardG = random.integer(from:130, to:250);
      if (random.try(percentSuccess:80)) ::<= {
        state.rewardItems = [
          Item.new(
            base:Item.database.getRandomFiltered(
              filter:::(value) <- 
                value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
                value.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS)
              
                          && value.tier <= 2
            ),
            rngEnchantHint:true, 
            forceEnchant:true
          )
        ]
      }
      
      if (random.try(percentSuccess:50)) ::<= {
        state.rewardItems->push(:
          Item.new(
            base:Item.database.getRandomFiltered(
              filter:::(value) <- 
                value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
                value.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS)
                          && value.tier <= 3
            ),
            rngEnchantHint:true, 
            forceEnchant:true
          )
        );
      }      
    },
    
    (RANK.B): ::<= {
      state.rewardG = random.integer(from:300, to:500);
      for(0, 1+random.number()*3) ::(i) {
        state.rewardItems->push(:
          Item.new(
            base:Item.database.getRandomFiltered(
              filter:::(value) <- 
                value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
                value.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS)
                          && value.tier <= 4
            ),
            rngEnchantHint:true, 
            forceEnchant:true
          )
        );
      }
    },    

    (RANK.A): ::<= {
      state.rewardG = random.integer(from:500, to:700);
      for(0, 1+random.number()*3) ::(i) {
        state.rewardItems->push(:
          Item.new(
            base:Item.database.getRandomFiltered(
              filter:::(value) <- 
                value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
                value.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS)
                          && value.tier <= 4
            ),
            rngEnchantHint:true, 
            forceEnchant:true
          )
        );
      }
      
      state.rewardItems->push(:
        Item.new(
          base:Item.database.getRandomFiltered(
            filter:::(value) <- value.hasNoTrait(:Item.TRAIT.UNIQUE) && value.equipType == Item.TYPE.RING
          ),
          rngEnchantHint:true, 
          forceEnchant:true
        )
      );      
    },    

    (RANK.S): ::<= {
      state.rewardG = random.integer(from:700, to:1000);
      for(0, 1+random.number()*3) ::(i) {
        state.rewardItems->push(:
          Item.new(
            base:Item.database.getRandomFiltered(
              filter:::(value) <- 
                value.hasNoTrait(:Item.TRAIT.UNIQUE) && 
                value.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS)
                && value.tier > 2
            ),
            rngEnchantHint:true, 
            forceEnchant:true
          )
        );
      }
      
      state.rewardItems->push(:
        Item.new(
          base:Item.database.getRandomFiltered(
            filter:::(value) <- value.hasNoTrait(:Item.TRAIT.UNIQUE) && value.equipType == Item.TYPE.TRINKET
          ),
          rngEnchantHint:true, 
          forceEnchant:true
        )
      );      
    },    

    (RANK.SS): ::<= {
      state.rewardG = random.integer(from:1100, to:1400);
      for(0, 1+random.number()*3) ::(i) {
        state.rewardItems->push(:
          Item.new(
            base:Item.database.getRandomFiltered(
              filter:::(value) <- 
                value.hasNoTrait(:Item.TRAIT.UNIQUE) && 
                value.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS)
                && value.tier >= 3
            ),
            rngEnchantHint:true, 
            forceEnchant:true
          )
        );
      }
      
      state.rewardItems->push(:
        Item.new(
          base:Item.database.getRandomFiltered(
            filter:::(value) <- value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
              value.tier > 1
          ),
          qualityHint : 'base:masterwork',
          rngEnchantHint:true, 
          forceEnchant:true
        )
      );      
    }, 



    (RANK.X): ::<= {
      state.rewardG = random.integer(from:5000, to:10000);
      for(0, 1+random.number()*4) ::(i) {
        state.rewardItems->push(:
          Item.new(
            base:Item.database.getRandomFiltered(
              filter:::(value) <- 
                value.hasNoTrait(:Item.TRAIT.UNIQUE) && 
                value.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS)
                && value.tier >= 3
            ),
            qualityHint : 'base:masterwork',
            rngEnchantHint:true, 
            forceEnchant:true
          )
        );
      }
      
      state.rewardItems->push(:
        Item.new(
          base:Item.database.getRandomFiltered(
            filter:::(value) <- value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
              value.equipType == Item.TYPE.RING
          ),
          qualityHint : 'base:masterwork',
          rngEnchantHint:true, 
          forceEnchant:true
        )
      );      

      
      state.rewardItems->push(:
        Item.new(
          base:Item.database.getRandomFiltered(
            filter:::(value) <- value.hasNoTrait(:Item.TRAIT.UNIQUE) &&
              value.equipType == Item.TYPE.TRINKET
          ),
          qualityHint : 'base:divine',
          rngEnchantHint:true, 
          forceEnchant:true
        )
      );      
    }
  }
}

// essentially an opaque wrapper for custom per-step 
// controllers of fields.
@:Quest = databaseItemMutatorClass.create(
  name : 'Wyvern.Quest',
  statics : {
    Guild : {
      get ::<- import(:'base/quest/guild.mt')
    },
    RANK : {
      get ::<- RANK
    },
    TRAIT : {
      get ::<- TRAIT
    },
    RANK2NAME : {
      get ::<- RANK2NAME
    }
  },
  items : {
    // the world ID of the issuer of the quest
    issuerID : -1, 
    
    // The visual name of the quest
    name : '',
    
    // WorldID of the island for this quest. Quests can only be on the same island
    islandID : -1,
    
    // full description of the quest
    description : '',
    
    // The name of the issuer
    issuerName : '',
    
    // the source field name (the quest originator)
    questSourceFieldName : '???',
    
    // the source island name
    questSourceIslandName : '???',
    
    // advertised position within the island midmap
    questIslandX : 0,
    questIslandY : 0,

    // advertised position of the origin within the island midmap
    questOriginX : 0,
    questOriginY : 0,
    
    // The world ID of the field that is the target of the quest (the location of the quest)
    fieldID : -1,
    
    // Where the quest leads.
    locationName : '',
    
    // If true, the quest can be turned in no matter what.
    forceComplete : false,

    // reward for turning in the quest in G
    rewardG : 0,
    
    // rewards for turning in the quest
    rewardItems : [],
    
    // Extra data for quests to store.
    data : empty,
    
    // The rank of the quest
    rank : -1,
  },
  
  database : Database.new(
    name:'Wyvern.Quest.Base',
    attributes : {
      id : String,
      // All possible description bases
      descriptions : Object,
      
      // Special traits that the quest has. Check the TRAIT enum
      traits : Number,
     

      events : Object,


      // Whether the quest is complete and able to be taken back 
      // for the reward.
      isComplete : Function,
      
      // the quest IDs that must be completed before this quest can be taken 
      dependsOn : Object,
      
      
    },
    reset,
    knownEvents : [
      // Called on the first time the quest is created.
      'onCreate',
      // Called when accepting the quest. This should generate 
      // any field to be visited.
      'onAccept',
      
      // Called when the quest is turned in.
      'onTurnIn',
      
      // when a player takes a step in either the field context
      'onStep',
      
      // when a new hour passes,
      'onIncrementTime',
      
      // The action to do when a field is entered.
      'onFieldEnter',
      
      // Cleanup after the quest is removed, whether given up or turned in
      'onFinish',
          
    ]
  ),
  
  define::(this, state) {
        
    this.interface = {
      initialize ::(parent) {
      },
      
      defaultLoad ::(base, issuer, rank) {
        state.data = {};
        state.base = base;
        state.rank = rank;
        state.name = '????';
        state.rewardItems = [];
        state.islandID = world.island.worldID
        state.issuerID = issuer.worldID;
        state.issuerName = issuer.name + ', the ' + issuer.species.name + (if(issuer.profession.id == 'base:none') '' else ' ' + issuer.profession.name)
        state.description = random.pickArrayItem(:base.descriptions);
        generateDefaultReward(state);
        base.emit(event:'onCreate', quest:this, issuer);
      },      
      
      
      
      setReward::(g, items) {
        state.rewardG = if (g == empty) state.rewardG else g;
        state.rewardItems = if (items) [...items] else state.rewardItems;
      },
      
      rewardG : {
        get ::<- state.rewardG
      },
      
      rewardItems : {
        get ::<- state.rewardItems
      },
      
      // optional function called by quests to give some revealing information on it.
      // Normal quests utilize this, but special quests may not
      markPosition ::(
        x, y, originX, originY, field
      ) {
        state.questSourceFieldName = world.field.name
        state.questSourceIslandName = world.island.name
        state.questIslandX = x
        state.questIslandY = y
        state.questOriginX = originX
        state.questOriginY = originY
      },
      
      // creates the quest, returning the field 
      // for where the quest belongs
      accept ::(island, issuer) {
        @:field = state.base.emit(event:'onAccept', quest:this, island, issuer);
        return field;
      },
      
      data : {
        get ::<- state.data
      },
      
      name : {
        get ::<- state.name,
        set ::(value) <- state.name = value      
      },
      
      issuerID : {
        get ::<- state.issuerID
      },
      
      isComplete : {
        get ::<- state.base.isComplete(quest:this, party:import(:'base/world.mt').party)
      },
      
      rank : {
        get ::<- state.rank
      },
      
      step ::(field, island){
        state.base.emit(event:'onStep', quest:this, field, island);
      },

      incrementTime ::(field, island){
        state.base.emit(event:'onIncrementTime', quest:this, field, island);
      },
      
      enterField ::(field) {
        state.base.emit(event:'onFieldEnter', quest:this, field:field);
      },
      
      quit :: {
        state.base.emit(event:'onFinish', quest:this)
      },
      
      nextHour ::<- state.base.emit(event:'onNextHour', quest:this),
      
      // Gets a good location for the quest
      getIslandOverworldLocation ::{
        // first get a danger level from the rank
        @:dangerRatio = if (state.rank == -1)
          random.float()
        else 
          state.rank / RANK.X
        breakpoint();
        return world.island.getPlacementLocation(
          dangerTarget   : dangerRatio,
          dangerVariance : 0.28,
          dangerLevelMinimum : 3
        ); 
      },
      
      turnIn ::(issuer) {
        state.base.emit(event:'onTurnIn', quest:this, issuer);
        
        windowEvent.queueDisplay(
          lines : [
            'Quest ' + this.name + ': Complete!',
            '',
            'Reward:',
            '',
            ...state.rewardItems->map(::(value) <- ' - ' + value.name),
            ' - ' + g(:state.rewardG)
          ],
          colorHints: Item.toColorHints(:state.rewardItems)
        );
        @:world = import(module:'base/world.mt');
        @:party = world.party;        
        foreach(state.rewardItems) ::(k, item) {
          party.inventory.add(:item);
        }
        state.rewardItems = [];
        state.base.emit(event:'onFinish', quest:this, issuer);
        windowEvent.queueCustom(
          onEnter::{
            party.addGoldAnimated(amount:state.rewardG);
          }
        );
      },
      
      description : {
        get :: <- state.description,
        set ::(value) <- state.description = value
      },
      
      whereAmI :: {
        when(state.questSourceFieldName == '???' ||
             state.questSourceIslandName == '???')
          windowEvent.queueMessage(
            text:'We don\'t know much about this mysterious quest, only that it was asked of us.'
          );
      
        if (framebuffer == empty)
          framebuffer = canvas.newFramebuffer();
          
        canvas.renderToFramebuffer(
          id : framebuffer,
          render :: {
            @:overmap = world.island.map;
            @:x = overmap.pointerX;
            @:y = overmap.pointerY;
            
            @:pc = overmap.pointerSymbol;
            overmap.pointerSymbol = '';
            
            if (this.isComplete) {
              overmap.setPointer(
                x: state.questOriginX / Map.CHUNK_SIZE,
                y: state.questOriginY / Map.CHUNK_SIZE
              );
            
            } else {
              overmap.setPointer(
                x: state.questIslandX / Map.CHUNK_SIZE,
                y: state.questIslandY / Map.CHUNK_SIZE
              );
            }
            overmap.render();
            @:center = overmap.mapCoordinatesToScreen(
              x: overmap.pointerX,
              y: overmap.pointerY
            );
            canvas.movePen(x:center.x-1, y:center.y  ); canvas.drawChar(:'>');
            canvas.movePen(x:center.x+1, y:center.y  ); canvas.drawChar(:'<');
            canvas.movePen(x:center.x  , y:center.y+1); canvas.drawChar(:'^');
            canvas.movePen(x:center.x  , y:center.y-1); canvas.drawChar(:'v');
            overmap.pointerSymbol = pc;
            overmap.setPointer(x:x, y:y);
          }
        );
      
        windowEvent.queueMessage(
          text: 'This quest was from ' + state.issuerName + '. It was acquired on the island ' + state.questSourceIslandName + '.' +
                state.issuerName + ' can be found within ' + state.questSourceFieldName + '.\n\n' +
                (if (this.isComplete) 
                  'Return to the issuer. They are marked on the map.'
                else
                  'The location of the quest area is marked on the map.'),
  
          leftWeight: 0.5,
          topWeight: 1,
          
          renderable : {
            render ::<- canvas.renderFramebuffer(
              id: framebuffer
            )
          }
        );

      },
      
      
      renderPrompt::(showCompleteness, topWeight, leftWeight) {
        if (topWeight == empty)
            topWeight = 0;
        canvas.renderTextFrameGeneral(
          lines:canvas.refitLines(
            input : [
              'Quest  : ' + state.name,
              'Issuer : ' + state.issuerName,
              if (state.rank < 0) '' else   
                'Rank   : ' + RANK2NAME[state.rank],
              '',
              state.description, 
              '',
              'Reward(s):',
              ...(if (state.base.traits & TRAIT.HIDDEN_REWARD != 0) 
                [' - ???']
              else
                state.rewardItems->map(::(value) <- ' - ' + value.name)
              ),
              if (state.rewardG) ' - ' + g(:state.rewardG) else '',
              if (showCompleteness == true) 
                'Status: ' + if (this.isComplete) 'Ready to turn in!' else 'In progress...' 
              else  
                ''
            ],
            maxWidth : canvas.width * 0.6
          ),
          topWeight,
          leftWeight
        );
      }
    }
  }
);


return Quest;
