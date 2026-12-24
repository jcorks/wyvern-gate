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
@:Database = import(module:'core/data/database.mt');



@:reset ::{

@:StatSet = import(module:'base/util/statset.mt');
@:windowEvent = import(module:'core/windowevent.mt');
@:canvas = import(module:'core/graphics/canvas.mt');
@:Battle = import(module:'base/battle.mt');
@:random = import(module:'core/random.mt');
@:Material = import(module:'base/item/material.mt');
@:Profession = import(module:'base/entity/profession.mt');
@:Item = import(module:'base/item.mt');
@:correctA = import(module:'base/util/correcta.mt');
@:g = import(module:'base/util/g.mt');
@:Scene = import(module:'base/scene.mt');
@:chooseMultiple = import(:'base/widgets/choosemultiple.mt');
@:lootget = import(:'base/widgets/lootget.mt');
@:Species = import(module:'base/entity/species.mt');



Interaction.newEntry(
  data : {
    name : 'Examine',
    id :  'base:examine',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      // jumps to the prev menu lock
      windowEvent.queueMessage(speaker:location.name, text:location.description);       
    }
  }
)

Interaction.newEntry(
  data : {
    name : 'Vandalize',
    id :  'base:vandalize',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      // this is so silly but ill make it do something one day
      windowEvent.queueMessage(text:'You try to vandalize the location, but you do a poor job.');       
      @:world = import(module:'base/world.mt')
      world.accoladeEnable(name:'hasVandalized');


      if (location.field.peaceful) ::<= {
        location.field.peaceful = false;
        windowEvent.queueMessage(text:'Even though you did a poor job, the people here are now aware of your aggression.');
      }        
    }
  }
)


Interaction.newEntry(
  data : {
    id :  'base:stairs',
    name : 'Stairs',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      

    }
  }
)



Interaction.newEntry(
  data : {
    id :  'base:describe-person',
    name : 'Describe',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      location.ownedBy.describe();
    }
  }
)


Interaction.newEntry(
  data : {
    id :  'base:redecorate',
    name : 'Redecorate',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      when (location.base.id != 'base:decoration') empty;
      location.field.data.decorationCh = ' '->setCharCodeAt(index:0, value:random.integer(from:33, to:126)); 
      location.field.map.getItem(:location).symbol = location.field.data.decorationCh
    }
  }
)

// D-tier horror. Still love it
Interaction.newEntry(
  data : {
    id :  'base:sit:chair-cursed',
    name : 'Sit Down',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      when(location.data.eeper) ::<= {
        windowEvent.queueMessage(
          text: location.data.eeper + ' is still in the chair. They seem to be no longer alive.'
        );      
      }
      
      windowEvent.queueChoices(
        prompt: 'Who will sit?',
        canCancel: true,
        choices: [...party.members]->map(to:::(value) <- value.name),
        onChoice::(choice) {
          when(choice == 0) empty;
          @whom = party.members[choice-1];
          
          location.name = whom.name + '\'s Chair';
          location.data.eeper = whom.name;
          
          windowEvent.queueMessage(
            text: whom.name + ' sits in the chair.'
          );

          windowEvent.queueMessage(
            speaker: whom.name,
            text: '"It feels kinda comfy. I don\'t know what I expected."'
          );
          
          windowEvent.queueMessage(
            text: whom.name + ' starts to yawn.'
          );          

          windowEvent.queueMessage(
            speaker: whom.name,
            text: '"Honestly it\'s very comfortable. Would you mind if we took a break?"'
          );          

          windowEvent.queueMessage(
            speaker: whom.name,
            text: '"I can\'t remember the last time sitting felt so... good..."'
          );          
  
          windowEvent.queueInputEvents(
            :[
              {input: 0, waitFrames:40}
            ]
          );

          windowEvent.queueMessage(
            text: whom.name + ' fell asleep.'
          );          

          windowEvent.queueInputEvents(
            :[
              {input: 0, waitFrames:40}
            ]
          );

          @:instance = import(module:'base/instance.mt');

          if (party.members->size == 1) ::<= {
            windowEvent.queueMessage(
              text: whom.name + ' stops breathing, as they take an eternal slumber in the chair.'
            );          
            instance.gameOver(reason: 'The chair claims ' + whom.name + '.');
          } else ::<= {
            windowEvent.queueMessage(
              text: 'The rest of the party tries to awaken them, but they\'re still asleep.'
            );          

            windowEvent.queueMessage(
              text: whom.name + ' stops breathing.'
            );          
            party.remove(member:whom);
          }

        }
      )
    }
  }
)

Interaction.newEntry(
  data : {
    id :  'base:break-door',
    name : 'Break Door',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:Entity = import(module:'base/entity.mt');
      @:Damage = import(module:'base/entity/damage.mt');
      windowEvent.queueChoices(
        prompt: 'The door seems breakable. Who breaks it open?',
        canCancel: true,
        
        choices: [...party.members]->map(to:::(value) <- value.name),
        onChoice::(choice) {
          when(choice == 0) empty;
          @whom = party.members[choice-1];
          @:ent = Entity.new(
            professionHint: 'base:blacksmith',
            speciesHint: 'base:cave-bat'
          );
          
          ent.name = "The Door";
          ent.stats.HP = 10;
          ent.hp = 10;
          
          windowEvent.queueMessage(text:whom.name + ' attempts to break the door.');
          
          if (random.flipCoin()) ::<= {
            
            ent.damage(
              attacker:whom, 
              damage: Damage.new(
                amount:10, 
                damageType:Damage.TYPE.PHYS, 
                damageClass:Damage.CLASS.HP,
                traits : Damage.TRAIT.UNBLOCKABLE
              ), 
              dodgeable: false, 
              exact: true
            );
        
          
          } else ::<= {
            
            ent.damage(
              attacker:whom, 
              damage: Damage.new(
                amount:5, 
                damageType:Damage.TYPE.PHYS, 
                damageClass:Damage.CLASS.HP,
                traits : Damage.TRAIT.UNBLOCKABLE
              ), 
              dodgeable: false, 
              exact: true
            );


            windowEvent.queueMessage(text:whom.name + ' swings again.');

            ent.damage(
              attacker:whom, 
              damage: Damage.new(
                amount:5, 
                damageType:Damage.TYPE.PHYS, 
                damageClass:Damage.CLASS.HP,
                traits : Damage.TRAIT.UNBLOCKABLE
              ), 
              dodgeable: false, 
              exact: true
            );
          }
        
          windowEvent.queueMessage(text: 'The way is now clear.');
          windowEvent.queueCallback(::{
            @:map = location.field.map;
            map.disableWall(x:location.x, y:location.y)
            map.removeIem(:location);
          });
          
        }
      )
    }    
  }
)


Interaction.newEntry(
  data : {
    id :  'base:chop-dark-tree',
    name : 'Chop down tree',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:Entity = import(module:'base/entity.mt');
      @:Damage = import(module:'base/entity/damage.mt');
      @:world = import(module:'base/world.mt')
      windowEvent.queueMessage(
        text: 'The ominous tree beckons you to chop it down.'
      );
      
      windowEvent.queueChoices(
        prompt: 'Who chops it down?',
        canCancel: true,
        
        choices: [...party.members]->map(to:::(value) <- value.name),
        onChoice::(choice) {
          when(choice == 0) empty;
          @whom = party.members[choice-1];
          @:ent = Entity.new(
            professionHint: 'base:blacksmith',
            speciesHint: 'base:cave-bat'
          );
          
          ent.name = "the Dark Tree";
          @:stats = ent.stats.save();
          stats.HP = 10;
          ent.stats.load(:stats);
          ent.hp = 10;
          
          windowEvent.queueMessage(text:whom.name + ' attempts to chop down the tree.');
          
          if (random.flipCoin()) ::<= {

            ent.damage(
              attacker:whom, 
              damage: Damage.new(
                amount:10, 
                damageType:Damage.TYPE.PHYS, 
                damageClass:Damage.CLASS.HP,
                traits : Damage.TRAIT.UNBLOCKABLE
              ), 
              dodgeable: false, 
              exact: true
            );
          
          } else ::<= {
        
            ent.damage(
              attacker:whom, 
              damage: Damage.new(
                amount:5, 
                damageType:Damage.TYPE.PHYS, 
                damageClass:Damage.CLASS.HP,
                traits : Damage.TRAIT.UNBLOCKABLE
              ), 
              dodgeable: false, 
              exact: true
            );


            windowEvent.queueMessage(text:whom.name + ' swings again.');

            ent.damage(
              attacker:whom, 
              damage: Damage.new(
                amount:5, 
                damageType:Damage.TYPE.PHYS, 
                damageClass:Damage.CLASS.HP,
                traits : Damage.TRAIT.UNBLOCKABLE
              ), 
              dodgeable: false, 
              exact: true
            );
          }
        
          windowEvent.queueMessage(text: 'The tree was chopped down.');
                    
          
          windowEvent.queueCustom(
            onEnter ::{
              @:map = location.field.map;
              map.disableWall(x:location.x, y:location.y)
              map.removeItem(:location);

              @val = random.number();
              if (world.data['interaction_base:chop-dark-tree'] == empty) {
                val = 0.75;
                world.data['interaction_base:chop-dark-tree'] = true;
              }
              // Bees!
              when (val > 0.9) ::<={
                windowEvent.queueMessage(text: 'Huh...? A nest fell out of the tree!');
                @:nest = Entity.new(
                  professionHint: 'base:dark-nest',
                  speciesHint: 'base:dark-nest'
                )
                nest.name = 'the Dark Nest'
                nest.heal(amount:9999, silent:true); 
                nest.healAP(amount:9999, silent:true);   
              
                windowEvent.queueCustom(
                  onEnter ::{
                    world.battle.start(
                      party,              
                      allies: party.members,
                      enemies: [
                        nest
                      ],
                      field: {},
                      onEnd::(result) {
                        @:instance = import(module:'base/instance.mt');
                        when(!world.battle.partyWon()) 
                          instance.gameOver(reason:'The party was wiped out.');
                      }
                    );                
                  }
                );
              }
              
              // ring :)
              when (val > 0.5) ::<={
                windowEvent.queueMessage(text: 'Huh...? Something shiny fell out of the tree...');
                windowEvent.queueCustom(
                  onEnter ::{
                    @:item = Item.new(
                      base:Item.database.find(id:'base:ring'),
                      rngEnchantHint:true, 
                      forceEnchant:true
                    )
                  
                    lootget(items:[item]);
                    party.inventory.add(:item);
                  }
                );
              }
              windowEvent.queueMessage(text: 'Huh...? Nothing fell out of the tree...');
            }
          ); 
          
          
        }
      )
    }    
  }
)

Interaction.newEntry(
  data : {
    id :  'base:press-pressure-plate',
    name : 'Press',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      
      windowEvent.queueChoices(
        prompt: 'Who will press it?',
        canCancel: true,
        choices: [...party.members]->map(to:::(value) <- value.name),
        onChoice::(choice) {
          when(choice == 0) empty;
          @whom = party.members[choice-1];
    
          when (location.data.pressed) ::<= {
            windowEvent.queueMessage(
              text: 'The plate was pressed but nothing happened.'
            );
          }
          if (location.data.trapped == true) ::<= {
            windowEvent.queueMessage(
              text: 'The pressure plate was trapped!'
            );
            (import(module:'base/map/trap.mt'))(location, party, whom);
            @:world = import(module:'base/world.mt')
            world.accoladeIncrement(name:'trapsFallenFor');                    
          } else ::<= {
            windowEvent.queueMessage(
              text: 'Something clicked elsewhere.'
            );        
          }
          location.data.pressed = true;        
        }
      )
    }    
  }

)


Interaction.newEntry(
  data : {
    id :  'base:examine-plate',
    name : 'Is this a trap...?',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:displayState ::(speaker){
        if (location.data.detected == true) ::<= {
          if (location.data.trapped == true) ::<= {
            windowEvent.queueMessage(
              speaker,
              text: '"It is very likely this is trapped."'
            );
          } else ::<= {
            windowEvent.queueMessage(
              speaker,
              text: '"It is very likely that this is safe."'
            );          
          }
        } else ::<= {
          windowEvent.queueMessage(
            speaker,
            text: '"It\'s hard to tell if it\'s trapped."'
          );                
        }
      }
      
      
      when (location.data.detected != empty) ::<= {
        displayState();
      }

      windowEvent.queueChoices(
        prompt: 'Who will examine it?',
        canCancel: true,
        choices: [...party.members]->map(to:::(value) <- value.name),
        onChoice::(choice) {
          when(choice == 0) empty;
          @whom = party.members[choice-1];
    
          @:test = location.field.island.newAggressor();
          if (random.try(percentSuccess:70))
            location.data.detected = (test.stats.INT < whom.stats.INT)
          else
            location.data.detected = false;
            
          displayState(speaker:whom.name);
         
        }
      )

    }    
  }

)



Interaction.newEntry(
  data : {
    id :  'base:talk',
    name : 'Talk',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- location.ownedBy != empty,
    interact ::(location, party) {
      // jumps to the prev menu lock
      @choices = [];
      if (location.ownedBy != empty)
        choices->push(value:location.ownedBy);
      foreach(location.occupants)::(index, person) {
        choices->push(value:person);
      }
      
      when (choices->keycount == 0)
        windowEvent.queueMessage(text:'No one is within the ' + location.base.name);       

      @talkee;
      
      
      @:talk = :: {

        // if cancelled
        when(talkee == empty) empty;


        if (location.peaceful == false && !talkee.isIncapacitated()) ::<= {
          @:Field = import(module:'base/map/field.mt');


          if (location.field.base.hasTraits(:Field.TRAIT.GUARDED)) ::<= {
            windowEvent.queueMessage(speaker:talkee.name, text:'Guards! Guards! Help!');
            Scene.start(id:'base:scene_guards0', onDone::{}, location, field:location.field);
          } else ::<= {
            @:world = import(module:'base/world.mt');
            windowEvent.queueMessage(speaker:talkee.name, text:'You never should have come here!');
            world.battle.start(
              party,              
              allies: party.members,
              enemies: [talkee],
              field: {},
              onEnd::(result) {
                @:instance = import(module:'base/instance.mt');
                when(!world.battle.partyWon()) 
                  instance.gameOver(reason:'The party was wiped out.');
              
                location.ownedBy = empty;                                    
              }
            );                
          }
        } else ::<= {
          talkee.interactPerson(
            party,
            location
          );
        }
      }
      
      
      if (choices->size == 1) ::<= {
        talkee = choices[0];              
        talk();
      
      } else ::<= {
        windowEvent.queueChoices(
          prompt: 'Talk to whom?',
          choices : [...choices]->map(to:::(value) <- value.name),
          canCancel : true,
          onChoice::(choice) {
            when(choice == 0) empty;
            talkee = choices[choice-1];              
            talk();
          }
        );
      }
    }
  }
)


Interaction.newEntry(
  data : {
    name: 'Buy Meal',
    id :  'base:eat:tavern',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      when (party.hunger.canEat == false)
        windowEvent.queueMessage(text:"The party isn\'t hungry enough to eat.");

      when (location.peaceful == false) ::<= {
        windowEvent.queueMessage(
          speaker: 'Bartender',
          text: "Nope. Not servin' ya. Get out."
        );
      }
      
      
      if (location.data.mealSpecial == empty ||
          location.data.mealSpecialDay != world.day) {
        location.data.mealSpecial = Item.new(
          base: Item.database.find(:'base:basic-food')
        );
        location.data.mealSpecialDay = world.day;
        @:qualifier = [
          'Baked',
          'Spiced',
          'Special',
          'Salted'
        ]
        location.data.mealSpecial.name = random.pickArrayItem(:qualifier) + ' ' + location.data.mealSpecial.name;
      }


      @:costPerPlate = (location.data.mealSpecial.price * Item.BUY_PRICE_MULTIPLIER*1.3)->floor
      windowEvent.queueMessage(
        speaker: 'Bartender',
        text: '"Today\'s special is ' + location.data.mealSpecial.name + '. It\'s '+ g(:costPerPlate) + ' per plate."' 
      );

      
      windowEvent.queueAskBoolean(
        prompt: 'Order the meal?',
        onChoice::(which) {
          when(which  == false) empty;
          when (party.inventory.gold < costPerPlate)
            windowEvent.queueMessage(text:'Not enough gold...');

          party.inventory.subtractGold(:costPerPlate);
          party.hunger.eatThese(:[location.data.mealSpecial]);
        }
      ); 
    }
  }
);

Interaction.newEntry(
  data : {
    name: 'Buy Drink',
    id :  'base:drink:tavern',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:story = import(module:'base/story.mt');
      @:world = import(module:'base/world.mt');
      when (location.peaceful == false) ::<= {
        windowEvent.queueMessage(
          speaker: 'Bartender',
          text: "Nope. Not servin' ya. Get out."
        );
      }
      
      windowEvent.queueAskBoolean(
        prompt: 'Buy a drink? (5G)',
        onChoice::(which) {
          when(which  == false) empty; 
      when (party.inventory.gold < 5)
        windowEvent.queueMessage(text:'Not enough gold...');
      
        party.inventory.subtractGold(amount:5);
        world.accoladeIncrement(name:'drinksTaken');                    
        
        windowEvent.queueMessage(
          text: random.pickArrayItem(list:
            [
              'The frothy drink calms your soul.',
              'Tastes a bit fruitier than you would have thought.',
              'The drink puts you at ease.',
            ]       
          )
        );   


        /*
        foreach(party.members)::(index, member) {
          if (member.ap < member.stats.AP)
            member.healAP(amount:member.stats.AP * 0.1);
        }
        */



        
        @:chance = random.number();
        match(true) {
          // normal
          (chance < 0.7)::<= {
            windowEvent.queueMessage(
              text:'Someone sits next to you.'
            );   
            
            @:talkee = location.field.island.newInhabitant();
            talkee.adventurous = true;
            
            
            
            talkee.interactPerson(
              party,
              location,
              skipIntro: true,
              onDone::{
                windowEvent.queueMessage(text:'You finish your drink.');                
              }
            );
          },
          

          // gamblist
          (chance < 0.85 && world.npcs.skie != empty && !world.npcs.skie.isIncapacitated() && !world.party.isMember(entity:world.npcs.skie))::<= {
            windowEvent.queueMessage(
              text:'Someone sits next to you...'
            );   
            
            if (story.skieEncountered) ::<= {
              windowEvent.queueMessage(
                text:'... wait it\'s.. huh.'
              );                 

              windowEvent.queueMessage(
                speaker: 'Wandering Gamblist',
                text:'"Hello again, stranger."'
              );                 

                  
            } else ::<= {
              story.skieEncountered = true;
              windowEvent.queueMessage(
                speaker: '???',
                text:'"Hello, stranger."'
              );                 

            }
            

            windowEvent.queueMessage(
              speaker: 'Wandering Gamblist',
              text:'"May I interest you in some... Entertainment? All it costs is an item of yours. Any will do."'
            );                 

            windowEvent.queueMessage(
              speaker: 'Wandering Gamblist',
              text:'"If you win, you get your item back and one of mine. If I win, well..."'
            );              


            windowEvent.queueAskBoolean(
              prompt:'Play a game?',
              onChoice::(which) {
                when(which == false) ::<= {
                  windowEvent.queueMessage(
                    speaker: 'Wandering Gamblist',
                    text:'"Suit yourself. Perhaps another time."'
                  );                 
                }     

                @:pickItem = import(module:'base/widgets/pickpartyitem.mt');
                pickItem(
                  canCancel:true, 
                  prompt: 'Wager which?',
                  topWeight : 0.5,
                  leftWeight : 0.5,
                  onPick::(item, equippedBy) {
                    when(item == empty) ::<= {
                      windowEvent.queueMessage(
                        speaker: 'Wandering Gamblist',
                        text:'"Suit yourself. Perhaps another time."'
                      );
                      windowEvent.jumpToTag(name:'pickItem', doResolveNext: true, goBeforeTag: true);
                                                        
                    }
                    
                  
                    windowEvent.queueMessage(
                      speaker: 'Wandering Gamblist',
                      text: '"Excellent. Now, we play."'                  
                    );
                    windowEvent.jumpToTag(name:'pickItem', doResolveNext: true, goBeforeTag: true);
                    
                    @:gamblist = import(module:'base/gambling/gamblist.mt');
                    gamblist.playGame(onFinish::(partyWins) {
                      when(!partyWins) ::<= {
                        windowEvent.queueMessage(
                          speaker: 'Wandering Gamblist',
                          text: '"Ah, well. Perhaps next time. A gamble is a gamble, after all."'                  
                        );
                        if (equippedBy != empty)
                          equippedBy.unequipItem(item:item);

                        item.throwOut();
                          
                        if (item.name->contains(key:'Wyvern Key of'))
                          world.accoladeEnable(name:'gotRidOfWyvernKey');    
                      }
                      @:offerJoin = world.accoladeEnabled(name:'wonGamblingGame') &&
                                    world.party.members->size < 3;
                      world.accoladeEnable(name:'wonGamblingGame');
                      
                      windowEvent.queueMessage(
                        speaker: 'Wandering Gamblist',
                        text: '"Ah, well done. A gamble is a gamble, after all."'                  
                      );
                      
                      if (offerJoin) 
                        windowEvent.queueMessage(
                          speaker: 'Wandering Gamblist',
                          text: '"Alternatively, I can offer my services..."'                  
                        );
                        
                      
                      windowEvent.queueChoices(
                        canCancel: false,
                        choices: 
                          if (offerJoin)
                            ['Get Prize', 'Join Party']
                          else 
                            ['Get Prize']
                        ,
                        onChoice::(choice) {
                          when(choice == 2) ::<= {
                            @:Species = import(module:'base/entity/species.mt');
                            @:Entity = import(module:'base/entity.mt');

                            windowEvent.queueMessage(
                              text: world.npcs.skie.name + ' joins the party!'
                            );        
                            party.add(member:world.npcs.skie);
                            world.npcs.skie = empty;
                            world.accoladeEnable(name:'recruitedOPNPC');
                            
                          }
                        
                        
                          @itemPrice = item.price;
                          @itemChoices = [];
                          
                          @itemMaterials = [
                            'base:gold',
                            'base:crystal',
                            'base:mythril',
                            'base:quicksilver',
                            'base:dragonglass',
                            'base:sunstone',
                            'base:moonstone',
                          ]
                          
                          @itemQualities = [
                            'base:durable',
                            'base:standard',
                            'base:kings',
                            'base:queens',
                            'base:masterwork',
                            'base:legendary'
                          ]
                          
                          for(0, 6)::(i) {
                            @newItem = Item.new(
                              base: Item.database.getRandomFiltered(
                                filter::(value) <- value.hasTraits(:
                                    Item.TRAIT.HAS_QUALITY
                                ) && value.hasAnyTrait(:
                                    Item.TRAIT.METAL |
                                    Item.TRAIT.APPAREL
                                ) && value.hasNoTrait(:Item.TRAIT.UNIQUE)

                              ),
                              rngEnchantHint:true,     
                              qualityHint : random.pickArrayItem(list:itemQualities),
                              materialHint : random.pickArrayItem(list:itemMaterials)
                            )  
                            itemChoices->push(value:newItem);                  
                          }

                          itemChoices->push(:Item.new(
                              base: Item.database.find(:'base:life-crystal'),
                              rngEnchantHint:true,     
                              qualityHint : random.pickArrayItem(list:itemQualities),
                              materialHint : random.pickArrayItem(list:itemMaterials)
                            )
                          );
                          
                          @:Inventory = import(module:'base/item/inventory.mt');
                          @inv = Inventory.new(size: 30);
                          foreach(itemChoices)::(i, it) {
                            inv.add(item:it);
                          }
                          
                          @:pickItemInv = (import(module:'base/widgets/pickitem.mt'));
                          pickItemInv(
                            canCancel : false,
                            onGetPrompt ::<- 'Pick a prize!',
                            topWeight : 0.5,
                            leftWeight : 0.5,
                            inventory:inv,
                            onPick::(item) {
                              windowEvent.queueMessage(
                                text: 'The party won the ' + item.name + '!'
                              );
                              
                              party.inventory.add(item);

                              windowEvent.queueMessage(
                                speaker: 'Wandering Gamblist',
                                text: '"Until next time..."'                  
                              );
                              windowEvent.jumpToTag(name:'pickItem', doResolveNext: true, goBeforeTag: true);
                            }
                          );                      
                        
                        }
                      );
                    });
                  }
                )


              }
            )          
          },


          

          // drunkard
          (chance < 0.88)::<= {              
          @:talkee = location.field.island.newInhabitant();
          talkee.supportArts = []; // drunk, no supports
          talkee.anonymize();
          windowEvent.queueMessage(
            text:'Someone stumbles toward you...'
          );

          windowEvent.queueMessage(
            speaker: '???',
            text: random.pickArrayItem(
              list: [
                '"Hhheeeyy whaddya ddoin heer"',
                '"wwwhaaat? did youu sayy to mee.??"',
                '"uugghht gett outtaa my waaayy"'
              ]
            )
          );

          @:world = import(module:'base/world.mt');
          world.accoladeEnable(name:'foughtDrunkard');
          world.battle.start(
            party,              
            allies: party.members,
            enemies: [talkee],
            field: {},
            onEnd::(result) {
              @:instance = import(module:'base/instance.mt');
              when(!world.battle.partyWon())
                instance.gameOver(reason:'The party was wiped out.');
            
              if (talkee.isDead) ::<= {
                windowEvent.queueMessage(
                  speaker: 'Bartender',
                  text:"You killed 'em...?"
                );              
                windowEvent.queueMessage(
                  speaker: 'Bartender',
                  text:"*sigh*"
                );              
                windowEvent.queueMessage(
                  text:'The guards are alerted of the death.'
                );              
                location.field.peaceful = false;
              } else ::<= {
                windowEvent.queueMessage(
                  speaker: 'Bartender',
                  text:'Gah, what a drunk. Sorry \'bout that.'
                );              
              }
                            
            }
          );              
          

          },
          
          default: 
          windowEvent.queueMessage(
            text:'The drink is enjoyed in solitude.'
          )
          
        }
                                    
                      
        }
      );
    }
  }
)

Interaction.newEntry(
  data : {
    name : 'Mine',
    id :  'base:mine',
    isAvailable ::(location, party) <- true,
    keepInteractionMenu : true,
    interact ::(location, party) {
      @:Entity = import(module:'base/entity.mt');

      if (location.data.charges == empty)
        location.data.charges = 5+random.number()*10;



      @:miners = party.members->filter(by:::(value) <- value.getEquipped(slot:Entity.EQUIP_SLOTS.HAND_LR).base.name == 'Pickaxe');
      when(miners->keycount == 0)
        windowEvent.queueMessage(text:'No party member has a pickaxe equipped. Ore cannot be mined.');

      when (location.data.charges <= 0)
        windowEvent.queueMessage(text:'The ore vein is depleted...');
        

      
      @:minerNames = [...miners]->map(to:::(value) <- value.name);
      
      // theres a funny exploit here, but im keeping it. Just call it your imagination
      @:mining ::(miner) {
        windowEvent.queueMessage(text:'*clank clank*');

        if (random.number() > 0.9) ::<= {
          windowEvent.queueMessage(speaker:miner.name, text:'Oh...?');

          @:item = Item.new(base:Item.database.find(id:'base:ore'));
          
          windowEvent.queueMessage(text:'The party obtained some Ore!');   

          when (party.inventory.isFull) ::<= {
            windowEvent.queueMessage(text:'The party\'s inventory is full...');   
          }
          party.inventory.add(item);


          location.data.charges -= 1;    
          
          
        } else ::<= {
          windowEvent.queueMessage(text:'Nothing yet...');

        }
        windowEvent.queueAskBoolean(
          prompt:'Continue?',
          onChoice::(which) {
            when(which == true)
              mining(miner);
          }
        );          
      }
      
      
      windowEvent.queueChoices(
        prompt: 'Who will mine?',
        choices: minerNames,
        canCancel : true,
        onChoice ::(choice) {
          @:miner = miners[choice-1];          
          when(choice == 0) empty;
          mining(miner);
        }
      );
      

      
    }
  }
)

Interaction.newEntry(
  data : {
    name : 'Smelt Ore',
    id :  'base:smelt-ore',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:ores = party.inventory.items->filter(by:::(value) <- value.base.name == 'Ore');
      
      when(ores->keycount < 2)
        windowEvent.queueMessage(text: 'The party doesn\'t have enough ore to smelt into ingots. 2 units of ore are required per ingot.');

      party.inventory.remove(item:ores[0]);
      party.inventory.remove(item:ores[1]);
      
      @:metal = Item.new(base:Item.database.find(:'base:ingot'));            
      windowEvent.queueMessage(text: 'Smelted 2 ore chunks into ' + correctA(word:metal.name) + '!');
      party.inventory.add(item:metal);          
        
    }

  }
)    

::<= {

  @:auction ::(playerEnabled, item, onDone) {
    @:onDoneReal = ::(entity, item, price) {
      windowEvent.jumpToTag(
        name: 'AUCTION',
        goBeforeTag: true
      );
      onDone(entity, item, price);
    }
    @:world = import(module:'base/world.mt');

    windowEvent.queueCustom(
      jumpTag : 'AUCTION',
      keep : true,
      renderable : {
        render ::{
          canvas.fill();
        } 
      }
    );

    windowEvent.queueMessage(
      speaker : 'Auctioneer',
      text: '"Step right up, folks! Todays auction is about to start!"'
    );

    windowEvent.queueMessage(
      speaker : 'Auctioneer',
      text: '"Gaze upon this beautiful ' + item.name + '!"'
    );

    item.describe();

    @price = random.integer(from:4000, to:9000);
    price = ((price / 100)->ceil) * 100
    
    @auctioners = [];
    for(0, 6) ::(i) {
      @whom = world.island.newInhabitant();
      whom.anonymize();

      auctioners->push(:{
        entity : whom,

        // what the auctioner thinks the item is worth
        guessWorth : (item.price * Item.SELL_PRICE_MULTIPLIER * (random.float() * 0.6 + 0.7))->ceil,

        // how motivated the person is to go above the perceived worth
        motivation : random.integer(from:0, to:10),
        
        sittingLeft : random.float(),
        sittingTop : random.float(),
      });
    }
    

    windowEvent.queueMessage(
      speaker : 'Auctioneer',
      text: '"The ' + item.name + ' will start at a bid.... of ' + g(:price) + '!"'
    );
    
    // current highest bidder
    @highestBidder;
    
    // going once, twice, three times
    @going = 0;
    
    @:auctionApply = ::(bidders) {
      
      when (going == 3) ::<= {
        windowEvent.queueMessage(
          speaker : 'Auctioneer',
          text: '"Sold! To ' + highestBidder.bidder.entity.name + ' for ' + g(:price) +'!!"'
        );
        onDoneReal(
          item,
          entity:highestBidder.bidder.entity,
          price
        );      
      }

      if (going == 0) ::<= {
        windowEvent.queueMessage(
          speaker : 'Auctioneer',
          text: '"Going for ' + g(:price) + '! ' + 
            if (highestBidder == empty) 
              'Any offers?"'
            else 
              random.pickArrayItem(:[
                'Do I hear anyone for ' + g(:price+100) + '?"',
                'Anyone, anyone? ' + g(:price+100) + '?"',
              ])
        );      
      } else ::<= {
        windowEvent.queueMessage(
          speaker : 'Auctioneer',
          text: '"' + g(:price) + ' for the ' + item.name + '! Going ' + 
            (match(going) {
             (1): 'once',
             (2): 'twice',
             default : '???'
            }) + '..."'
          )
      }


      if (bidders->size == 0) ::<= {
        going += 1;
      } else ::<= {
        going = 0;
        // next sort lowest bid to highest
        bidders->sort(
          ::(a, b) <- a.amount > b.amount
        )
        foreach(bidders) ::(k, v) {
          // has to be higher
          when (price == v.amount) empty;

          price = v.amount;
          windowEvent.queueMessage(
            speaker : v.bidder.entity.name,
            text : '"' + g(:v.amount) + '!"',
            leftWeight : v.bidder.sittingLeft,
            topWeight : v.bidder.sittingTop
          );
        }
        
        highestBidder = bidders[bidders->size-1];
      }
      
      windowEvent.queueCustom(
        onEnter :: {
          auctionStep()
        }
      );    
    }
    

    @:auctionStep = ::{
      @bidders = [];
      foreach(random.scrambled(:auctioners->filter(::(value) <- highestBidder == empty || value != highestBidder.bidder))) ::(k, auc) {
        @diff = (auc.guessWorth - price) / auc.guessWorth;
        
        // uh oh, current price is greater than they think its worth 
        // lets check their motivation
        @:doIt = if (diff < 0) ::<= {
          // more outside of the range, the less motivation will work
          @chanceToBid = (auc.motivation * 10)+(diff*2) * 100;
          when(chanceToBid < 0) false;
          return random.try(percentSuccess:chanceToBid);
          
        // else they will probably bid
        } else ::<= {
          return random.try(percentSuccess:95);
        }
        
        
        // okay! theyre going to bid, but how much?
        if (doIt) ::<= {
          @bid = (if (diff < 0)
            price + random.integer(from:1, to:9) * 900
          else 
            price + (((auc.guessWorth - price) / (1 + random.float()*1.5)) / 100)->ceil * 100
          )
          bidders->push(:{
            bidder : auc,
            amount : bid
          })
        }
      }
      
      if (playerEnabled) ::<= {
        when (highestBidder != empty && (
          world.party.isMember(:highestBidder.bidder.entity) ||
          world.party.inventory.gold < price
        ))
          auctionApply(:bidders);
  
        @:playerBid = ::{          
          windowEvent.queueChoices(
            prompt: 'Bid at : ' + g(:price),
            choicesMatch : [
              "Examine item", ::{
                item.describe();
                playerBid();
              },
              
              "Bid", ::{
                @val = 0.0;
                
                @:currentBid ::<- ((price + val * price) / 100)->ceil * 100
                
                windowEvent.queueSlider(
                  defaultValue: 0.5,
                  increments : 100,
                  
                  onHover ::(fraction) {
                    val = fraction;
                  },
                  
                  onChoice ::(fraction) {
                    @bid = currentBid();
                    
                    when(bid > world.party.inventory.gold) ::<= {
                      windowEvent.queueMessage(
                        text: 'The party cannot afford this bid.'
                      );
                      playerBid();
                    }
                    
                    bidders->push(:{
                      bidder : {
                        entity : world.party.members[0]
                      },
                      amount : bid
                    })  
                    auctionApply(:bidders)                  
                  },
                  
                  renderable : {
                    render ::{
                      canvas.renderTextFrameGeneral(
                        topWeight : 0,
                        leftWeight : 0.5,
                        lines : [
                          'Current bid :  ' + g(:price),
                          'Your bid    :  ' + g(:currentBid())
                        ]
                      );
                    } 
                  }
                );
              }
            ],
            canCancel : true,
            onCancel ::{
              auctionApply(:bidders);
            }
          );
        }
        playerBid();
      } else ::<= {
        auctionApply(:bidders);
      }

    }
    
    if (playerEnabled) ::<= {
      @:tooPoor = world.party.inventory.gold < price;
      if (tooPoor) ::<= {
        windowEvent.queueMessage(
          text: 'The party could not afford the starting bid.'
        );
      }
      
      windowEvent.queueAskBoolean(
        prompt: if (tooPoor) 'Watch the auction anyway?'
                  else 
                'Join the auction?',
        onChoice::(which) {
          when(which == false) 
            onDoneReal();
          
          auctionStep();
        }
      )  
      
    } else
      auctionStep();



  }


  Interaction.newEntry(
    data : {
      name : 'Place Auction',
      id :  'base:place-auction',
      keepInteractionMenu : true,
      isAvailable ::(location, party) <- true,
      interact ::(location, party) {
        @:world = import(module:'base/world.mt');

        when (location.inventory.isEmpty) ::<= {
          windowEvent.queueMessage(
            text: "It looks like auction house is closed for the rest of the day."
          );
        }

        windowEvent.queueMessage(
          text: "The auction house requires a fee of " + g(:3000) + " to put something up for auction."
        );

        when(world.party.inventory.gold < 3000)
          windowEvent.queueMessage(
            text: "The party can\'t afford the fee."
          );



        windowEvent.queueAskBoolean(
          prompt: 'Put something up for auction?',
          onChoice::(which) {
            when(which == false) empty;
            
            
            @:bougieFilter = ::(value) <- (value.price * Item.SELL_PRICE_MULTIPLIER) > 9999
            when(world.party.inventory.items->filter(:bougieFilter)->size == 0) ::<= {
              windowEvent.queueMessage(
                text: "The party has no auctionable items: the party\'s items are too cheap to sell at an auction."
              );
            }

            import(:'base/widgets/pickitem.mt')(
              topWeight: 0.5,
              leftWeight : 0.5,
              filter : bougieFilter,
              inventory: world.party.inventory,
              canCancel : true,
              keep: false,
              onPick::(item) {
                windowEvent.queueAskBoolean(
                  prompt: 'Put up ' + item.name + ' for auction?',
                  onChoice::(which) {
                    when(which == false) empty;

                    party.inventory.subtractGold(amount:3000);

                    auction(
                      playerEnabled : false,
                      item,
                      onDone ::(item, price, entity) {
                        world.party.inventory.remove(:item);
                        entity.inventory.add(:item);
                        location.inventory.clear();
                                              
                        world.party.addGoldAnimated(amount:price);
                      }
                    )  
                  }
                );
              }
            );
          }
        );

       

      }
    }
  )

  Interaction.newEntry(
    data : {
      name : 'Join Auction',
      id :  'base:join-auction',
      keepInteractionMenu : true,
      isAvailable ::(location, party) <- true,
      interact ::(location, party) {
        when (location.inventory.isEmpty) ::<= {
          windowEvent.queueMessage(
            text: "It looks like auction house is closed for the rest of the day."
          );
        }

        auction(
          playerEnabled : true,
          item: location.inventory.items[0],
          onDone ::(item, price, entity) {
            @:world = import(module:'base/world.mt');
            if (entity != empty && world.party.isMember(:entity)) ::<= {
              windowEvent.queueMessage(
                text: "The party won the " + item.name + '.'
              );
              world.party.addGoldAnimated(amount:-price);
              world.party.inventory.add(:item);            
            }
            location.inventory.clear();
          }
        )          
      }
    }
  )



}



Interaction.newEntry(
  data : {
    name : 'Sell',
    id :  'base:sell:shop',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {

      when(location.ownedBy == empty)
        windowEvent.queueMessage(
          text: "No one is at the shop to sell you anything."
        );
        
      when(location.ownedBy.isIncapacitated())
        windowEvent.queueMessage(
          text: location.ownedBy.name + ' is incapacitated and cannot sell you anything.'
        );


      when (location.peaceful == false && location.ownedBy != empty) ::<= {
        windowEvent.queueMessage(
          speaker: location.ownedBy.name,
          text: "You're not welcome here!!"
        );
        world.battle.start(
          party,              
          allies: party.members,
          enemies: [location.ownedBy],
          field: {},
          onEnd::(result) {
            @:instance = import(module:'base/instance.mt');
            if (!world.battle.partyWon()) 
              instance.gameOver(reason:'The party was wiped out.');
          }
        );
      }

      @:world = import(module:'base/world.mt');
      when (world.time < world.TIME.MORNING || world.time > world.TIME.EVENING)
        windowEvent.queueMessage(text: 'The shop appears to be closed at this hour..');              

      import(:'base/widgets/buyinventory.mt')(
        inventory:location.inventory,
        shopkeep: location.ownedBy,
        sellMode: true
      );
    },
    

    
  }
)
Interaction.newEntry(
  data : {
    name : 'Expand Bag',
    id :  'base:bag:shop',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      when(party.inventory.maxItems > 100)
        windowEvent.queueMessage(text: 'The party\'s bag is the max size already.');
    
      @:cost = (200 + 30*(party.inventory.maxItems - 15)**1.3)->floor;
      windowEvent.queueMessage(text: 'The shopkeep offers to exchange your bag for a larger one. This new one will hold 5 additional items, making the capacity ' + (party.inventory.maxItems + 5) + ' items. This upgrade will cost ' + g(g:cost) +'.');
      when(party.inventory.gold < cost)
        windowEvent.queueMessage(text: 'The party cant afford to upgrade their bag.');
      windowEvent.queueAskBoolean(
        prompt: 'Expand bag for ' + cost + 'G?',
        onChoice::(which) {
          when(which == false) empty;
          
          party.inventory.maxItems += 10;
          windowEvent.queueMessage(text: 'The party\'s bag can now hold ' + party.inventory.maxItems + ' items.');
          party.addGoldAnimated(amount:-cost, onDone::{});
        }
      );              
            
    }
  }
);

Interaction.newEntry(
  data : {
    name : 'Appraise',
    id :  'base:appraise',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      when(location.ownedBy == empty)
        windowEvent.queueMessage(
          text: "No one is at the shop to appraise anything."
        );
        
      when(location.ownedBy.isIncapacitated())
        windowEvent.queueMessage(
          text: location.ownedBy.name + ' is incapacitated and cannot appraise anything.'
        );


      when (location.peaceful == false && location.ownedBy != empty) ::<= {
        windowEvent.queueMessage(
          speaker: location.ownedBy.name,
          text: "You're not welcome here!!"
        );
        world.battle.start(
          party,              
          allies: party.members,
          enemies: [location.ownedBy],
          field: {},
          onEnd::(result) {
            @:instance = import(module:'base/instance.mt');
            if (!world.battle.partyWon()) 
              instance.gameOver(reason:'The party was wiped out.');
          }
        );
      }
      
      when (world.time < world.TIME.MORNING || world.time > world.TIME.EVENING)
        windowEvent.queueMessage(text: 'The shop appears to be closed at this hour..');              

      
      
      @:appraisable = party.inventory.items->filter(::(value) <- value.needsAppraisal);
      when (appraisable->size == 0) ::<= {
        windowEvent.queueMessage(speaker: location.ownedBy.name, text: '"You do not seem to have anything in your inventory that is appraisable."');              
      }
      
      windowEvent.queueMessage(speaker: location.ownedBy.name, text: '"Ah, you seem to have some things I can appraise. It costs 75G for the first appraisal and an additional 50G for each appraisal of the same item."');              
      windowEvent.queueMessage(speaker: location.ownedBy.name, text: '"If you think I am incorrect, you can ask for further appraisals. Just know that it will cost more..."');              

      @:appraise ::(item){
        windowEvent.queueMessage(speaker: location.ownedBy.name, text: 
          random.pickArrayItem(:[
            '"Let\'s see here..."',
            '"Hmmm..."',
            '"Ah, it looks like..."',
            '"Interesting..."'
          ])
        );              
        
        world.party.inventory.remove(:item);
        @:newItem = item.appraise();
        
        windowEvent.queueMessage(speaker: location.ownedBy.name, text: '"Here\'s what I think:"');
        newItem.describe();
        
        @:decide = ::{
          windowEvent.queueChoices(
            prompt: newItem.name + '...',
            
            choices: [
              'Check again',
              'Accept appraisal',
              'Deny appraisal'
            ],
            canCancel : false,
            
            onChoice::(choice) {
              when(choice == 1) ::<= {
                newItem.describe();
                decide();
              }
              when(choice == 3) ::<= {
                windowEvent.queueMessage(speaker: location.ownedBy.name, text: '"Hmm, perhaps I was mistaken..."');
                party.inventory.add(:item);
              }
              
              windowEvent.queueMessage(speaker: location.ownedBy.name, text: '"Excellent. Happy to help."');
              party.inventory.add(:newItem);
            }
          );
        }
        decide();
      }


      @:appraisePick ::{
        @:pickItem = import(module:'base/widgets/pickitem.mt');
        pickItem(
          inventory: party.inventory,
          filter ::(value) <- value.needsAppraisal,
          canCancel: true,
          leftWeight : 0.5,
          topWeight : 0.5,
          keep : true,
          prompt: 'Appraise which?',
          onPick::(item) {
            @:cost = 75 + item.appraisalCount*50;
            
            when (cost > party.inventory.gold) ::<= {
              windowEvent.queueMessage(text:"The party cannot afford the cost of the appraisal");
              appraisePick();
            }
            
            windowEvent.queueAskBoolean(
              prompt: 'Appraise '+item.name+ ' for ' + g(:cost) + '?',
              onChoice::(which) {
                party.addGoldAnimated(
                  amount: -cost,
                  onDone ::{
                    appraise(:item);                  
                  }
                );
              }
            );
          }
        );       
      }

      windowEvent.queueAskBoolean(
        prompt: "Appraise items?",
        onChoice ::(which) {
          when(which == false) empty;
          appraisePick();         
        }
      );
      
    }
  }
)


Interaction.newEntry(
  data : {
    name : 'Buy',
    id :  'base:buy:shop',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      
      @seller = location.ownedBy
      
      if (seller == empty) {
        seller = ::? {
          foreach(location.field.locations) ::(k, v) {
            if (v.base.id == 'base:shop') {
              breakpoint();
              send(:v.ownedBy);
            }
          }
        }      
      }
      
      when(seller == empty)
        windowEvent.queueMessage(
          text: "No one is here to sell you anything."
        );
        
      when(seller.isIncapacitated())
        windowEvent.queueMessage(
          text: seller.name + ' is incapacitated and cannot sell you anything.'
        );


      when (location.peaceful == false && seller != empty) ::<= {
        windowEvent.queueMessage(
          speaker: seller.name,
          text: "You're not welcome here!!"
        );
        world.battle.start(
          party,              
          allies: party.members,
          enemies: [seller],
          field: {},
          onEnd::(result) {
            @:instance = import(module:'base/instance.mt');
            if (!world.battle.partyWon()) 
              instance.gameOver(reason:'The party was wiped out.');
          }
        );
      }
      
      when (world.time < world.TIME.MORNING || world.time > world.TIME.EVENING)
        windowEvent.queueMessage(text: 'The shop appears to be closed at this hour..');              

      
      import(:'base/widgets/buyinventory.mt')(
        inventory:location.inventory,
        shopkeep: seller
      );
    }
  }
)




Interaction.newEntry(
  data : {
    name : 'Purchase Arts',
    id :  'base:buy:arts',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      @:Arts = import(:'base/arts.mt');
      @:ArtsDeck = import(:'base/arts/deck.mt');
      

      when(location.ownedBy == empty)
        windowEvent.queueMessage(
          text: "No one is at the shop to sell you anything."
        );
        
      when(location.ownedBy.isIncapacitated())
        windowEvent.queueMessage(
          text: location.ownedBy.name + ' is incapacitated and cannot provide this service.'
        );

      windowEvent.queueMessage(
        speaker: 'Arts Tecker',
        text: '"Here\'s what I have. Take a look. Each costs 125G."'
      );




      if (location.data.arts == empty) ::<= {
        location.data.arts = [];
        
        for(0, 15)::(i) {
          location.data.arts->push(:Arts.database.getRandomFiltered(::(value) <-
            value.hasNoTrait(:Arts.TRAIT.SPECIAL) &&
            value.hasTraits(:Arts.TRAIT.SUPPORT)
          ).id);
        }
      }
      

      @:pickArt = import(:'base/widgets/pickart.mt');
      pickArt(
        onGetList::<- location.data.arts,
        keep: true,
        canCancel: true,
        prompt: 'Arts for sale:',
        onChoice ::(art, category) {
          art = Arts.database.find(:art);
          
          windowEvent.queueAskBoolean(
            prompt: 'Learn new Support Arts for 125G?',
            onChoice::(which) {
              when(which == false) empty;


              when(world.party.inventory.gold < 125)
                windowEvent.queueMessage(
                  text: 'The party cannot afford this Art.'
                );


              world.party.addGoldAnimated(amount:-125, onDone::{
                location.data.arts->remove(:location.data.arts->findIndex(:art.id));
                world.party.queueCollectSupportArt(arts:[art]);
              });
            }      
          );
         
        },
        canCancel: true 
      );
        
    }
  }
)




Interaction.newEntry(
  data : {
    name : 'Uncover Art',
    id :  'base:uncover:arts',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      when(location.ownedBy == empty)
        windowEvent.queueMessage(
          text: "No one is at the shop to sell you anything."
        );
        
      when(location.ownedBy.isIncapacitated())
        windowEvent.queueMessage(
          text: location.ownedBy.name + ' is incapacitated and cannot provide this service.'
        );

      windowEvent.queueMessage(
        speaker: 'Arts Tecker',
        text: '"For merely 150G, I can unlock new Arts within you for use in battle."'
      );


      when(world.party.inventory.gold < 150)
        windowEvent.queueMessage(
          text: 'The party cannot afford this service.'
        );

      windowEvent.queueAskBoolean(
        prompt: 'Learn new Support Arts for 150G?',
        onChoice::(which) {
          when(which == false) empty;
          
          world.party.addGoldAnimated(amount:-150, onDone::{
            windowEvent.queueMessage(
              speaker: 'Arts Tecker',
              text: '"Deep within your soul, I unlock your potential..."'            
            );
            
            world.party.queueCollectSupportArt();

            windowEvent.queueMessage(
              speaker: 'Arts Tecker',
              text: '"Enjoy your new Arts... Haha..."'            
            );
          });
        }      
      );
    },
  }
)


Interaction.newEntry(
  data : {
    name : 'Exchange Arts',
    id :  'base:trade:arts',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      when(location.ownedBy == empty)
        windowEvent.queueMessage(
          text: "No one is at the shop to sell you anything."
        );
        
      when(location.ownedBy.isIncapacitated())
        windowEvent.queueMessage(
          text: location.ownedBy.name + ' is incapacitated and cannot provide this service.'
        );

      windowEvent.queueMessage(
        speaker: 'Arts Tecker',
        text: '"For 3 of your reserve Arts, I may give you one from my collection..."'
      );


      when(world.party.arts->size < 3)
        windowEvent.queueMessage(
          text: 'The party does not have 3 Arts in the Trunk for trading.'
        );

      windowEvent.queueAskBoolean(
        prompt: 'Trade 3 arts for a new one?',
        onChoice::(which) {
          when(which == false) empty;
          
          windowEvent.queueMessage(
            speaker: 'Arts Tecker',
            text: '"Choose 3 Support Arts to trade..."'            
          );
          
          
          
          @:choiceItems = [];
          @:choiceNames = [];
          
          @:Arts = import(:'base/arts.mt');
          @:ArtsDeck = import(:'base/arts/deck.mt');
          
          foreach(world.party.arts) ::(k, v) {
            for(0, v.count) ::(i) {
              choiceItems->push(:v.id);
              choiceNames->push(:Arts.database.find(:v.id).name);
            }
          }
          
          @hoveredArt;
          chooseMultiple(
            choiceItems,
            choiceNames,
            count: 3,
            prompt: 'Trade arts',
            leftWeight: 1,
            renderable : {
              render :: {
                when(hoveredArt == empty) empty;
                Arts.renderArt(
                  id:hoveredArt,
                  topWeight: 0.5,
                  leftWeight: 0
                );                  
              }
            },
            onHover::(item) {
              hoveredArt = item;
            },
            
            onChoice::(items) {          
              windowEvent.queueMessage(
                text: 'The Arts Tecker uses magick of some kind on the party...'            
              );

              world.party.queueCollectSupportArt();

              foreach(items) ::(k, id) {
                world.party.takeSupportArt(:id);
              }

              windowEvent.queueMessage(
                speaker: 'Arts Tecker',
                text: '"Enjoy your new Art... Haha..."'            
              );
            }
          );
        }
      );
    },
  }
)


Interaction.newEntry(
  data : {
    name : 'Forge',
    id :  'base:forge',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
    
      @:Entity = import(module:'base/entity.mt');

      @:items = party.inventory.items->filter(by:::(value) <- value.base.id == 'base:ingot');
      when(items->keycount == 0)
        windowEvent.queueMessage(text:'No suitable ingots or materials were found in the party inventory.');


      @charge = false;
      @smith = empty;

      @:smithingDo ::(item, ingot) {
        @:material = ingot.data.RAW_MATERIAL;

        @:output = Item.new(
          base:Item.database.find(id:item),
          materialHint: material
        );
        
        windowEvent.queueMessage(
          speaker: smith.name,
          text: 
            if (smith.profession.id == 'base:blacksmith')
              '"No problem!"'
            else if (smith.species.hasTraits(:Species.TRAIT.NO_COMMON_SPEAK))
              '"..."'
            else
              '"I\'m no blacksmith, but I\'ll try my best!"'
        );

        @success = if (smith.profession.id == 'base:blacksmith') true else random.flipCoin();                     
        

        windowEvent.queueMessage(
          text:'*clank clank*'
        );


        if (success) ::<= {
          party.inventory.remove(item:ingot);
          windowEvent.queueMessage(
            text:smith.name + ' forged a ' + output.name
          );
          
          windowEvent.queueCustom(
            onEnter ::{
              party.inventory.add(item:output);                                                    
            }
          );         
        } else ::<= {
          windowEvent.queueMessage(
            text: 'Due to their inexperience, ' + smith.name + ' burned their paw while mishandling the forge tools and was unable to produce anything.'
          );

          @:Damage = import(module:'base/entity/damage.mt');
          smith.damage(
            attacker: smith,
            damage: Damage.new(
              amount: 1,
              damageType: Damage.TYPE.FIRE,
              damageClass: Damage.CLASS.HP
            ),
            dodgeable : false,
            critical : false
          );
        }       
      }


      @:smithingInAction = :: {
         
        @:itemNames = [...items]->map(to:::(value) <- value.name);

        windowEvent.queueChoices(
          prompt: 'Which material?',
          choices: itemNames,
          canCancel: true,
          onChoice::(choice) {
            @:ore = items[choice-1];

            windowEvent.queueAskBoolean(
              prompt:'Smith with ' + ore.name + '?',
              onChoice::(which) {
                when(which == false) empty;

                @:canMake = smith.getCanMake();
                @:canMakeNames = [...canMake]->map(to:::(value) <- Item.database.find(id:value).name);
                windowEvent.queueChoices(
                  prompt:smith.name + ' - ' +
                    if (smith.species.hasTraits(:Species.TRAIT.NO_COMMON_SPEAK))
                      '"...!"'
                    else
                     '"Here\'s what I can make:"',
                  choices: canMakeNames,
                  canCancel: true,
                  onChoice::(choice) {
                    when(choice == 0) empty;

                    when (party.isMember(entity:smith)) 
                      smithingDo(ingot:ore, item:canMake[choice-1]);
                    party.addGoldAnimated(
                      amount:-300,
                      onDone ::{
                        smithingDo(ingot:ore, item:canMake[choice-1]);           
                      }                  
                    );              
                  }
                )
              }
            )
          }
        );     
      }

    
      @:smiths = party.members->filter(by:::(value) <- value.profession.id == 'base:blacksmith');

      @:choosePartySmith ::{
        @hasHammer = [...party.members]->filter(
          by:::(value) <- value.getEquipped(
            slot:Entity.EQUIP_SLOTS.HAND_LR
          ).base.id == 'base:smithing-hammer'
        );
        
        windowEvent.queueAskBoolean(
          prompt: 'Have a party member work the forge?',
          onChoice::(which) {
            when(which == false) empty;

            when(hasHammer->size == 0)
              windowEvent.queueMessage(
                text: 'No one in the party has a Smithing Hammer equipped. Working the forge requies a Smithing Hammer in hand.'
              );

            @:hammerNames = [...hasHammer]->map(to:::(value) <- value.name);
            windowEvent.queueChoices(
              prompt: 'Who should work the forge?',
              choices: hammerNames,
              canCancel: true,
              onChoice::(choice) {
                when(choice == 0) empty;

                smith = hasHammer[choice-1];
                smithingInAction();
              
              }
            );              
          }
        );
      };

      if (smiths->keycount == 0) ::<= {
        windowEvent.queueMessage(text:'No one in your party can professionally work the forge (no one is a Blacksmith)');

        @:world = import(module:'base/world.mt');
        if (world.time < world.TIME.MORNING || world.time > world.TIME.EVENING) ::<= {
          windowEvent.queueMessage(text:'The Blacksmith here would normally be able to forge for you, but the blacksmith is gone for the night.');
          choosePartySmith();
        } else ::<= {
          windowEvent.queueMessage(text:'The Blacksmith offers to work the forge for you.');
          windowEvent.queueMessage(text:'While you don\'t have a Blacksmith, it is common for most folk to be able to use a forge for some items. Typically, Blacksmiths are preferred because of their larger amount of expertise and knowledge working the forge.');


          windowEvent.queueAskBoolean(
            prompt: 'Hire Blacksmith to forge for 300G?',
            onChoice::(which) {
              when(which == false) choosePartySmith();
              when(party.inventory.gold < 300)
                windowEvent.queueMessage(text:'The party cannot afford to pay the Blacksmith.');
              
              smith = location.ownedBy;
              charge = true;
              smithingInAction();
            }
          );
        }
      } else ::<= {
        choosePartySmith();      
      }
      
    },
    

    
  }
)

Interaction.newEntry(
  data : {
    name : 'Enter Gate',
    id :  'base:enter-gate',
    isAvailable ::(location, party) <- true,
    keepInteractionMenu : false,
    interact ::(location, party) {



      @:keys = party.getAllItems(::(value) <- value.base.sortType == Item.SORT_TYPE.KEYS)[0];
      @:keynames = keys->map(::(value) <- value.name);
      when(keys->keycount == 0)
        windowEvent.queueMessage(text:'Entering a gate requires a key. The party has none.');
        
      
        
      windowEvent.queueChoices(
        prompt: 'Enter with which?',
        choices: keynames,
        canCancel: true,
        onChoice:::(choice) {
          when(choice == 0) empty;
          @:key = keys[choice-1];
          @:world = import(module:'base/world.mt');

          when (key.islandID == world.island.worldID)
            windowEvent.queueMessage(text:'You\'re already on the island that this Key accesses. Try a different Key.');

          windowEvent.queueMessage(text:'As the key is pushed in, the gate gently whirrs and glows with a blinding light...');
          windowEvent.queueMessage(text:'As you enter, you feel the world around you fade.', renderable:{render::{canvas.fill();}});
          windowEvent.queueMessage(text:'...', renderable:{render::{canvas.fill();}});
          
          windowEvent.queueCustom( 
            onEnter::{
            @:Field = import(module:'base/map/field.mt');
            @:instance = import(module:'base/instance.mt');


            world.loadIsland(key, onDone::(island) {
              @:gate = world.island.landmarks->filter(::(value) <- value.base.id == 'base:wyvern-gate')[0];
              when(gate == empty)
                error(:'Visiting an island in this manner requires a wyvern gate to exist on the target island.');

              world.island.findLocation(:gate.portalID).portal.use(
                startAnimationRenderable : {
                  render ::{
                    canvas.fill();
                  }
                },
                onLoad ::{
                  @:loc = world.field.locations->filter(::(value) <- value.base.id == 'base:gate')[0];
                  when(loc == empty)
                    error(:'Visiting a wyvern-gate field without a gate location is unsupported when traveling in this manner.');
                  world.field.map.setPointer(x:loc.x, y:loc.y);
                }
              );
            });
          });
        }
      );
    },
  }
)

Interaction.newEntry(
  data : {
    name : 'Warp to ???',
    id :  'base:warp-floor',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      when(location.data.warpPoint == empty)
        windowEvent.queueMessage(
          text: 'The warp column doesn\'t seem active.'
        );
      
      windowEvent.queueMessage(
        renderable : {
          render :: {
            canvas.fill();
          }
        },
        text: 'The party was teleported elsewhere on the floor.'
      );
      
      @:warp = [...location.field.locations]->filter(by::(value) <- value.worldID == location.data.warpPoint)[0]
      
      when(warp == empty)
        windowEvent.queueMessage(
          text: 'The warp column doesn\'t seem active.'
        );
      
      location.field.map.setPointer(
        x:warp.x,
        y:warp.y
      );
    },
  }
)    

  
// specifically for exploring different areas of dungeons.
Interaction.newEntry(
  data : {
    name : 'Next Floor',
    id :  'base:next-floor',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      
      if (location.targetField == empty) ::<={
      
        if (location.field.floor > 5 && random.number() > 0.5 - (0.2*(location.field.floor - 5))) ::<= {
          @:Field = import(module:'base/map/field.mt');
          
          location.targetField = Field.new(
            island : location.field.island,
            base:Field.database.find(id:'base:shrine-lost-floor')
          );
          location.targetField.loadContent();

        } else ::<= {
          @:Field = import(module:'base/map/field.mt');
          
          location.targetField = Field.new(
            island : location.field.island,
            base:Field.database.find(id:location.field.base.id),
            floorHint:location.field.floor+1
          )
          location.targetField.loadContent();
          
          location.targetField.name = 'Shrine ('+location.targetField.floor+'F)';
        }

        location.targetFieldEntry = location.targetField.getRandomEmptyPosition();      
      }

      windowEvent.queueMessage(
        text:'The party travels to the next floor.'
      );
      
      windowEvent.queueCustom(
        onEnter:: {
          @:instance = import(module:'base/instance.mt');
          when(location.targetField.visit() == false) empty;
          location.targetField.map.setPointer(
            x:location.targetFieldEntry.x,
            y:location.targetFieldEntry.y
          );
          location.targetField.travel();
        }
      )
    },
  }
)  


Interaction.newEntry(
  data : {
    name : 'Go Deeper',
    id :  'base:next-floor-cave',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      
      if (location.targetField == empty) ::<={
      
        if (location.field.floor > 2 && random.flipCoin()) ::<= {
          @:Field = import(module:'base/map/field.mt');
          
          location.targetField = Field.new(
            island : location.field.island,
            base:Field.database.find(id:'base:cave-last-floor')
          );
          location.targetField.loadContent();

        } else ::<= {
          @:Field = import(module:'base/map/field.mt');
          
          location.targetField = Field.new(
            island : location.field.island,
            base:Field.database.find(id:'base:cave'),
            floorHint:location.field.floor+1
          )
          location.targetField.loadContent();
          
          location.targetField.name = 'Cave ('+location.targetField.floor+'F)';
        }

        location.targetFieldEntry = location.targetField.getRandomEmptyPosition();      
      }

      windowEvent.queueMessage(
        text:'The party goes deeper within...'
      );
      
      windowEvent.queueCustom(
        onEnter:: {
          @:instance = import(module:'base/instance.mt');
          when(location.targetField.visit() == false) empty;
          location.targetField.loadContent();
          location.targetFieldEntry = location.targetField.getRandomEmptyPosition();      
          location.targetField.map.setPointer(
            x:location.targetFieldEntry.x,
            y:location.targetFieldEntry.y
          );
          location.targetField.travel();
        }
      )
    },
  }
)  


Interaction.newEntry(
  data : {
    name : 'Escape',
    id :  'base:escape',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      windowEvent.queueMessage(
        text: 'This looks like it leads back to the entrance.'
      );
      windowEvent.queueAskBoolean(
        prompt: 'Leave the area?',
        canCancel: true,
        onChoice::(which) {
          when (which == false) empty;
          
          windowEvent.queueCustom(
            onEnter::{
              @:world = import(module:'base/world.mt');
              world.island.visit();
            }
          )        
        }
      )
    },
  }
)  





Interaction.newEntry(
  data : {
    name : 'Next Floor?',
    id :  'base:next-floor-fake',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:MapEntity = import(module:'base/map/mapentity.mt');
      @:world = import(module:'base/world.mt');
      windowEvent.queueMessage(text: 'The stairs lead nowhere.');

      
      @:x = location.x;
      @:y = location.y;
      @:items = location.field.mapEntityController.mapEntities->filter(
        ::(value) <- value.position.x == x && value.position.y == y
      );
      breakpoint();
      when(items->size == 0) 
        empty;

      ::? {
        foreach(items) ::(k, v) {
          if (v->type == MapEntity.type) ::<= {
            world.battle.start(
              party,              
              allies: party.members,
              enemies: v.entities,
              field: {},
              onEnd::(result) {
                @:instance = import(module:'base/instance.mt');
                when (!world.battle.partyWon()) 
                  instance.gameOver(reason:'The party was wiped out.');
                v.remove();
              }
            );        
            send();
          }
        }
      }
    }
  }
)  




Interaction.newEntry(
  data : {
    name : 'Climb Up',
    id :  'base:climb-up',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {

      windowEvent.queueMessage(text:'The party uses the ladder to climb up to the surface.');

      windowEvent.queueCustom(
        onEnter ::{
          location.field.island.travel(
            startAnimationRenderable : location.field.map
          );
        }
      );
    },
  }
)  



Interaction.newEntry(
  data : {
    name : 'Explore Pit',
    id :  'base:explore-pit',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      breakpoint();
      if (location.targetField == empty || location.targetField.map == empty) ::<={
        @:Field = import(module:'base/map/field.mt');
        

        location.targetField = Field.new(
          island : location.field.island,
          base:Field.database.find(id:'base:treasure-room')
        )
        location.targetField.loadContent();
        location.targetFieldEntry = location.targetField.getRandomEmptyPosition();
      }
      @:instance = import(module:'base/instance.mt');

      when(location.targetField.visit() == false) empty
      location.targetField.map.setPointer(
        x:location.targetFieldEntry.x,
        y:location.targetFieldEntry.y
      );
      location.targetField.travel();
    }
  }
)      
      
  
Interaction.newEntry(
  data : {
    name : 'Steal',
    id :  'base:steal',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:Entity = import(module:'base/entity.mt');
    
      // the steal attempt happens first before items 
      //
      when (location.inventory.items->keycount == 0) ::<= {
        windowEvent.queueMessage(text: "There was nothing to steal.");              
      }
      
      @:item = random.pickArrayItem(list:location.inventory.items);
      windowEvent.queueMessage(text:'Stole ' + item.name);

      when(party.inventory.isFull) ::<= {
        windowEvent.queueMessage(text: '...but the party\'s inventory was full.');
      }

      @:world = import(module:'base/world.mt')
      world.accoladeEnable(name:'hasStolen');

      if (location.ownedBy != empty && !location.ownedBy.isIncapacitated()) ::<= {
        when (random.flipCoin()) ::<= {
          windowEvent.queueMessage(
            text: "The stealing goes unnoticed."
          );        
        }
        windowEvent.queueMessage(
          speaker: location.ownedBy.name,
          text: "What do you think you're doing?!"
        );
        windowEvent.queueMessage(
          speaker: location.ownedBy.name,
          text: "Guards!!!"
        );


        @:e = [
          location.field.island.newInhabitant(professionHint:'base:guard'),
          location.field.island.newInhabitant(professionHint:'base:guard')            
        ];
        
        foreach(e)::(index, guard) {
          guard.equip(
            item:Item.new(
              base:Item.database.find(
                id:'base:halberd'
              ),
              qualityHint:'base:standard',
              materialHint: 'base:mythril',
              rngEnchantHint: true
            ),
            slot: Entity.EQUIP_SLOTS.HAND_R,
            silent:true, 
            inventory:guard.inventory
          );

          guard.equip(
            item:Item.new(
              base: Item.database.find(
                id:'base:plate-armor'
              ),
              qualityHint:'base:standard',
              materialHint: 'base:mythril',
              rngEnchantHint: true
            ),
            slot: Entity.EQUIP_SLOTS.ARMOR,
            silent:true, 
            inventory:guard.inventory
          );
          guard.name = 'Bodyguard ' + (index+1);
        }
        
        e->push(value:location.ownedBy);


        @:world = import(module:'base/world.mt');
        world.battle.start(
          party,              
          allies: party.members,
          enemies: e,
          field: {},
          onEnd::(result) {
            @:instance = import(module:'base/instance.mt');
            if (!world.battle.partyWon()) 
              instance.gameOver(reason:'The party was wiped out.');

          }
        );
                  
        if (location.field.peaceful) ::<= {
          location.field.peaceful = false;
          windowEvent.queueMessage(text:'The people here are now aware of your aggression.');
        }        


      }
      



      location.inventory.remove(item);
      party.inventory.add(item);          
    },
  }
)



Interaction.newEntry(
  data : {
    name : 'Rest',
    id :  'base:rest',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @level = party.members[0].level;
    
      @:cost = (level * (party.members->keycount)) * 2;
    
      windowEvent.queueAskBoolean(
        prompt: 'Rest for ' + g(g:cost) + '?',
        onChoice::(which) {
          when(which == false) empty;

          when(party.inventory.gold < cost)
            windowEvent.queueMessage(text:'Not enough gold...');

          party.inventory.subtractGold(amount:cost);


          windowEvent.queueMessage(
            text: 'A restful slumber is welcomed...',
            renderable : {
              render::<- canvas.fill()
            }
          );          



          // get those refreshing 7 hours!
          @:world = import(module:'base/world.mt');
          ::? {
            forever ::{
              world.incrementTime();
              if (world.time == world.TIME.MORNING)
                send();            
            }
          }

          windowEvent.queueMessage(
            text: 'The party is refreshed.'
          );

          foreach(party.members)::(i, member) {
            member.rest();
          }


        }
      );
    },
  }
)

Interaction.newEntry(
  data : {
    name : 'Learn Profession',
    id :  'base:learn-profession',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      when(location.data.professionSet == empty)
        windowEvent.queueMessage(
          text: 'This location does not provide any professions to learn.'
        );
    
      @:names = [];
      foreach(party.members)::(i, member) {
        names->push(value:member.name);
      }
      
      windowEvent.queueChoices(
        prompt: 'Learn which profession?',
        choices : location.data.professionSet->map(::(value) <- Profession.find(:value).name),
        canCancel: true,
        keep : false,
        onChoice::(choice) {
          @:profession = Profession.find(:location.data.professionSet[choice-1]);


          windowEvent.queueChoices(
            leftWeight: 0.5,
            topWeight: 0.5,
            choices: names,
            prompt: 'Whom?',
            canCancel: true,
            onChoice:::(choice) {

              when(choice == 0) empty;
              
              @:whom = party.members[choice-1];
              @cost = 
                if ((whom.profession.traits & Profession.TRAIT.NON_COMBAT) != 0)
                  5*((whom.level + whom.stats.sum/30)*10)->ceil //<- real skills take a bit to teach
                else
                  ((whom.level + whom.stats.sum/30)*10)->ceil
                ;
                
              // unlearnable professions are normally permanent
              when(whom.profession.learnable == false)
                windowEvent.queueMessage(
                  text: whom.name + ' can\'t learn this profession.'
                );

              when(whom.professions->findIndex(:profession) != -1)
                windowEvent.queueMessage(
                  text: whom.name + ' is already ' + correctA(word:profession.name) + '.'
                );
              
              windowEvent.queueMessage(
                text:
                  'Profession: ' + profession.name + '\n\n' +
                  profession.description + '\n' +
                  'Weapon affinity: ' + Item.database.find(id:profession.weaponAffinity).name
              );


              if ((profession.traits & Profession.TRAIT.NON_COMBAT) != 0)
                windowEvent.queueMessage(
                  text: 'Since ' + profession.name + ' is a non-combat profession, this school will teach ' + whom.name + ' all the profession Arts immediately. However, this will cost more to teach than other professions.'
                );



              windowEvent.queueMessage(
                text: 'Teaching ' + whom.name + ' to be ' + correctA(:profession.name) + ' ' + profession.name + ' will cost ' + g(g:cost) + '.'
              );

              when(party.inventory.gold < cost)
                windowEvent.queueMessage(
                  text: 'The party cannot afford this.'
                );


              windowEvent.queueAskBoolean(
                prompt: 'Continue?',
                onChoice:::(which) {
                  when(which == false) empty;
                  party.addGoldAnimated(
                    amount:-cost,
                    onDone::{
                      whom.autoLevelProfession(:profession);

                      windowEvent.queueMessage(
                        text: '' + whom.name + " has learned how to be " + correctA(word:profession.name) + '.'
                      );

                      windowEvent.queueMessage(
                        text: 'Their currently active profession can be changed in the Party menu.'
                      );                

                      
                      if ((profession.traits & Profession.TRAIT.NON_COMBAT) != 0) ::<= {
                        for(0, profession.arts->size) ::(i) {
                          whom.autoLevelProfession(:profession);                      
                        }
                        windowEvent.queueMessage(
                          text: 'The school has taught ' + whom.name + ' all available Arts for this profession. They can be equipped at any time.'
                        );                
                      }
                    }
                  );     
                }
              );
            }
          );




        }
      );
    },
  }
)    

Interaction.newEntry(
  data : {
    name : 'Bet',
    id :  'base:bet',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:Entity = import(module:'base/entity.mt');
      @:getAWeapon = ::(from)<-
        Item.new(
          base:Item.database.getRandomFiltered(
            filter:::(value) <- value.hasTraits(
              :Item.TRAIT.WEAPON 
            ) && value.hasNoTrait(:Item.TRAIT.UNIQUE)
          )
        )          
      ;
      
      @:generateTeam ::(other){
        @:count = 3;
        @:members = [];

        for(0, count)::(i) {
          @:combatant = location.field.island.newInhabitant();
          @:weapon = getAWeapon(from:combatant);
          combatant.equip(item:weapon, slot:Entity.EQUIP_SLOTS.HAND_LR, silent:true, inventory: combatant.inventory);

          members->push(value:combatant);
        }     
        
        @name = 'The ' + Material.getRandom().name + ' ' + getAWeapon().base.name + 's';
        
        // prevent same names from occurring
        if (other != empty && name == other.name) ::<= {
          ::? {
            forever::{
              when(name != other.name) send();
              name = 'The ' + Material.getRandom().name + ' ' + getAWeapon().base.name + 's';
            }
          }
        }
       
         
        return {
          name : name,
          members : members
        }
      }

      @teamA;
      @teamB;
      @hasChampion = false;
      if (location.data.bet_winningTeam != empty) ::<= {
        hasChampion = true;
        teamA = location.data.bet_winningTeam;
        foreach(location.data.bet_winningTeam.members) ::(k, member) {
          member.heal(amount:100000, silent:true);
          member.healAP(amount:100000, silent:true);
        }   
        location.data.bet_winningTeam = empty;
      } else ::<= {
        teamA = location.data.bet_teamA;
      }

      teamB = location.data.bet_teamB;
      
      
      if (teamA == empty) teamA = generateTeam(:teamB);
      if (teamB == empty) teamB = generateTeam(:teamA);

      location.data.bet_teamA = teamA;
      location.data.bet_teamB = teamB;
        
    



      windowEvent.queueMessage(
        text:'The croud cheers furiously as the teams get ready.'
      );
      
      if (!hasChampion) ::<= {
        windowEvent.queueMessage(
          speaker:'Announcer',
          text:'The next match is about to begin! Here we have "' + teamA.name + '" up against "' + teamB.name + '"! Place your bets!'
        );
      } else ::<= {
        windowEvent.queueMessage(
          speaker:'Announcer',
          text:'The next match is about to begin! Here we have the reigning champions "' + teamA.name + '" up against "' + teamB.name + '"! Place your bets!'
        );      
      }


      windowEvent.queueChoices(
        choices: [
          teamA.name + ' stats',
          teamB.name + ' stats',
          'place bet'
        ],
        canCancel: true,
        keep: true,
        jumpTag: 'Bet',
        onChoice::(choice) {          
          when(choice == 0) empty;
          
          match(choice-1) {
            // team A examine
            (0): ::<= {
              @counter = 0;
              foreach(teamA.members)::(k, member) {
                windowEvent.queueMessage(text:teamA.name + ' - Member ' + (counter+1));
                member.describe();
                counter += 1
              }
            },

            // team B examine
            (1): ::<= {
              @counter = 0;
              foreach(teamB.members)::(k, member) {
                windowEvent.queueMessage(text:teamB.name + ' - Member ' + (counter+1));
                member.describe();
                counter += 1
              }
            },
            
            // bet
            (2): ::<= {
            
              @bet = 0;
              
              @:bets = [
                50,
                100,
                200,
                500,
                2000,
                5000,
                15000,
                50000,
                100000,
                1000000
              ];
              
        
              @:payout ::(isTeamA) {
                when(teamA.members->size == teamB.members->size) bet;
                
                when(isTeamA == true) ::<= {
                  @frac = teamA.members->size / teamB.members->size;
                  return (((1 / frac)**2) * bet)->floor
                }

                @frac = teamB.members->size / teamA.members->size;
                return (((1 / frac)**2) * bet)->floor

              }
                          
              
              windowEvent.queueChoices(
                prompt: 'Bet how much?',
                choices: [...bets]->map(to:::(value) <- g(g:value)),
                canCancel: true,
                onChoice::(choice) {
                  when(choice == 0) empty;
                  bet = bets[choice-1];
                  
                  when(party.inventory.gold < bet)
                    windowEvent.queueMessage(text:'The party cannot afford this bet.');
                    
                  windowEvent.queueChoices(
                    prompt: 'Bet on which team?',
                    choices: [
                      teamA.name + '(payout: +' + (payout(isTeamA:true)) + ')',
                      teamB.name + '(payout: +' + (payout(isTeamA:false)) + ')'
                    ],
                    canCancel: true,
                    onChoice::(choice) {
                      when(choice == 0) empty;                            
                      @betOnA = choice == 1;
                      
                      @:world = import(module:'base/world.mt');
                      // Sorry, cheaters!
                      random.freeze();
                      world.battle.start(
                        party,              
                        allies: teamA.members,
                        enemies: teamB.members,
                        field: {},
                        renderable : {
                          render:: {
                            canvas.fill();                          
                          }
                        },
                        onTurn ::(field, entity, battle) {
                          if (random.number() < 0.7) ::<= {
                            windowEvent.queueMessage(text:random.pickArrayItem(list:[
                              '"YEAH, tear them limb from limb!"',
                              'The croud jeers at team ' + (if (random.number() < 0.5) teamA.name else teamB.name) + '.',  
                              'The croud goes silent.',
                              'The croud goes wild in an uproar.',
                              'The crowd murmurs restlessly.',
                              'The crowd gasps.'
                            ]));
                          }
                        },
                        npcBattle: true,
                        onEnd::(result) {
                          random.thaw();
                          @aWon = ::? {
                            foreach(result) ::(k ,entity) {
                              foreach(teamA.members) ::(i, member) {
                                if (member == entity) send(message:true);
                              }
                            }
                            return false;
                          }
                        
                          @win = payout(isTeamA:betOnA);
                          if (aWon) ::<= {
                            windowEvent.queueMessage(
                              text: teamA.name + ' wins!'
                            );                  
                            location.data.bet_winningTeam = teamA;
                            foreach(teamA.members) ::(k, member) {
                              when(!member.isIncapacitated()) empty;
                              windowEvent.queueMessage(
                                text:member.name + ' of team ' + teamA.name + ' was carried out of the arena...'
                              );
                              teamA.members->remove(key:teamA.members->findIndex(value:member));
                            }
                          
                          } else ::<= {
                            windowEvent.queueMessage(
                              text: teamB.name + ' wins!'
                            );                  
                            location.data.bet_winningTeam = teamB;
                            foreach(teamB.members) ::(k, member) {
                              when(!member.isIncapacitated()) empty;
                              windowEvent.queueMessage(
                                text:member.name + ' of team ' + teamB.name + ' was carried out of the arena...'
                              );
                              teamB.members->remove(key:teamB.members->findIndex(value:member));
                            }
                          }
                          
                          location.data.bet_teamA = empty;
                          location.data.bet_teamB = empty;
                          
                          
                          
                          // payout
                          if ((betOnA && aWon) || (!betOnA && !aWon)) ::<= {
                            world.accoladeEnable(name:'wonArenaBet');
                            windowEvent.queueMessage(
                              text:'The party won ' + g(g:win) + '.'
                            );                  
                            party.addGoldAnimated(
                              amount:win,
                              onDone::{
                                windowEvent.jumpToTag(name:'Bet', goBeforeTag:true, doResolveNext:true);                            
                              }
                            );
                          } else ::<= {
                            windowEvent.queueMessage(
                              text:'The party lost ' + g(g:bet) + '.'
                            );                  
                            party.addGoldAnimated(
                              amount:-bet,
                              onDone::{
                                windowEvent.jumpToTag(name:'Bet', goBeforeTag:true, doResolveNext:true);                            
                              }
                            );
                          }  
                        }  
                      );                       
                    }
                  );
                }
              );
            }
          }            
        }
      );

      
      
      
      
    
         
    },
    

    
  }
  
  
        
) 
Interaction.newEntry(
  data : {
    name : 'Open Chest',
    id :  'base:open-chest',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      @:items = [...location.inventory.items];
      when(items->keycount == 0)
        windowEvent.queueMessage(text:'The chest was empty.');
      
      
      world.accoladeIncrement(name:'chestsOpened');      
      windowEvent.queueMessage(text:'The party opened the chest...');
      
      when(items->size > world.party.inventory.slotsLeft) ::<= {
        windowEvent.queueMessage(text: '...but the party\'s inventory was too full.');
      }
      
      lootget(items);      
      foreach(items)::(i, item) {
        world.party.inventory.add(item);
      }
      location.inventory.clear();

    
      @:amount = (20 + random.number()*20)->floor;
      windowEvent.queueMessage(text:'The party found ' + g(g:amount) + '.');
      world.party.addGoldAnimated(amount, onDone::{});  

    }
  }
)        

Interaction.newEntry(
  data : {
    name : 'Open Chest',
    id :  'base:open-magic-chest',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      @:items = [...location.inventory.items];
      when(items->keycount == 0)
        windowEvent.queueMessage(text:'The chest was empty.');
      
      @:keys = world.party.inventory.items->filter(::(value) <- value.base.id == 'base:tiny-key');
      
      @:getStuff = ::{
        windowEvent.queueMessage(text:'The party opened the chest...');
        windowEvent.queueMessage(text:'The magic chest billows out a murky mist as its opened.');
        
        when(items->size > world.party.inventory.slotsLeft) ::<= {
          windowEvent.queueMessage(text: '...but the party\'s inventory was too full.');
        }

        lootget(items);      
        foreach(items)::(i, item) {
          world.party.inventory.add(item);
        }
        location.inventory.clear();
            
      }

      when(location.data.unlocked) getStuff();
      
      windowEvent.queueMessage(text:'The ornate chest appears to be magically locked. It has a tiny keyhole on the front.');
      

      when(keys->size == 0) ::<= {
        windowEvent.queueMessage(text:'The party does not have a proper key to open it.');
      }



      windowEvent.queueAskBoolean(
        prompt: 'Use a Tiny Key to open?',
        onChoice::(which) {
          when(which == false) empty;
          location.data.unlocked = true;
          
          windowEvent.queueMessage(text: 'The Tiny Key disappears with use.');
          world.party.inventory.removeByID(:'base:tiny-key');
        
          world.accoladeIncrement(name:'chestsOpened');      
          getStuff();
        }
      )





      /*
      windowEvent.queueMessage(text:'The magic chest billows out a murky mist as its opened.');
      windowEvent.queueMessage(text:'The mist is so thick, its hard to see inside of it.');
      windowEvent.queueMessage(text:'It appears to beckon for items to be placed inside. It looks as if theres enough room for 3 items.');

      when (party.inventory.items->size < 3)
        windowEvent.queueMessage(text:'The party hasn\'t 3 items to place inside...');

      e
      windowEvent.queueAskBoolean(
        prompt: 'Place items inside?',
        onChoice::(which) {
          when(which == false) empty;
            
          @:pick3 = ::<= {
            @which = [];   
            @dummy = party.inventory.clone();       
            return ::(doAfter) { 
              when (which->size == 3) 
                doAfter(items:which);
                          
              @:pickItem = import(module:'base/widgets/pickitem.mt');
              pickItem(
                inventory:dummy, 
                canCancel:true,
                topWeight: 0.5,
                leftWeight: 0.5, 
                onGetPrompt::{
                  return 'Pick ' + match(which->size) {
                    (0): '1st',
                    (1): '2nd',
                    (2): '3rd'
                  } + ' item'
                },
                onPick ::(item) {
                  dummy.remove(item);
                  which->push(value:item);
                  pick3(doAfter);
                  windowEvent.jumpToTag(name:'pickItem', doResolveNext: true, goBeforeTag: true);
                }
              ); 
            }
          };
          
          pick3(doAfter::(items) {
            foreach(items)::(index, item) {
              if (item.name->contains(key:'Wyvern Key of'))
                world.accoladeEnable(name:'gotRidOfWyvernKey');    
              
              party.inventory.remove(item);
            }
            @:world = import(module:'base/world.mt');
            
            windowEvent.queueMessage(text:'After the 3rd item, the chest shines brightly.');
            windowEvent.queueMessage(text:'Something is rising out...');

            // spin the wheel for a prize! Possibilities:
            // Tablet (10%)
            // Weapon with x5 nice enchants (42%)
            // Armor/clothing with x5 nice enchants (42%)
            // Ring with x5 nice enchantments(5%)
            // Life Crystal with x5 nice enchantments(1%)
            @:ItemEnchant = import(module:'base/item/enchant.mt');

            @:get5positiveEffects ::{
              @:out = [];
              for(0, 3) ::(i) {
                out->push(:ItemEnchant.database.getRandomFiltered(::(value) <-
                  value.hasNoTrait(:ItemEnchant.TRAIT.SPECIAL) &&
                  value.priceMod > 0
                ).id);
              }
              return out;
            }
            
            
            @message = 'The party received ' + correctA(word:item.item.name);
            windowEvent.queueMessage(text: message);

            party.inventory.add(item:item.item);            
          });
        }                 
      );*/
    }
  }
)  


Interaction.newEntry(
  data : {
    name : 'Drink Water',
    id :  'base:drink-fountain',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      
      windowEvent.queueMessage(text:'The party took turns drinking from the fountain.');
    
      foreach(world.party.members) ::(index, member) {
        if (member.hp < member.stats.HP/2)
          member.heal(amount: member.stats.HP * 0.1);

      }
      
      
      windowEvent.queueMessage(text:
        random.pickArrayItem(list:[
          'The party feels slightly refreshed.',
          'Everyone was slightly refreshed by the drink.',
          'A welcomed rest for the party.'
        ])
      );
    }
  }
) 

Interaction.newEntry(
  data : {
    name : 'Heal',
    id :  'base:healing-circle',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      when(location.data.used)
        windowEvent.queueMessage(text:'This healing circle is no longer active.');
        
      @:world = import(module:'base/world.mt');
      
      windowEvent.queueMessage(text:'The party goes within the healing circle.');
    
      foreach(world.party.members) ::(index, member) {
        member.heal(amount: member.stats.HP);
      }
      
      
      windowEvent.queueMessage(text:
        random.pickArrayItem(list:[
          'The party feels refreshed.',
          'A welcomed rest for the party.'
        ])
      );
      location.data.used = true;
    }
  }
) 


Interaction.newEntry(
  data : {
    name : 'Revive',
    id :  'base:revival-circle',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {        
      @:world = import(module:'base/world.mt');
      windowEvent.queueMessage(text:'The party goes within the revival circle.');

      @revived = false 
      foreach(world.party.members) ::(index, member) {
        if (member.isDead) {
          member.revive();
          revived = true;
        }
      }
      
      when(revived == false) 
        windowEvent.queueMessage(
          text: 'Nothing happened.'
        );
      
      windowEvent.queueMessage(text:
        random.pickArrayItem(list:[
          'The party feels tingly.'
        ])
      );
    }
  }
) 


Interaction.newEntry(
  data : {
    name : 'Improve Equipment',
    id :  'base:improve-item',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {        
      import(module:'base/widgets/pickpartyitem.mt')(
        filter ::(value) <- value.material != empty,
        canCancel: true,
        keep: false,
        onPick ::(item, equippedBy) {
          windowEvent.queueChoices(
            prompt: item.name,
            choices : [
              'Check',
              'Improve'
            ],
            canCancel: true,
            keep: true,
            onChoice::(choice) {
              match(choice) {
               (1): 
                item.describe(),
               (2): 
                (import(module:'base/widgets/itemimprove.mt'))(inBattle: false, user:equippedBy, item)
              }
            }
          );
        
        }
      );
      
    
    }
  }
) 


Interaction.newEntry(
  data : {
    name : 'Approach',
    id :  'base:pray-statue',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');


      @whom;
      @:approach = :: {
        windowEvent.queueMessage(text:whom.name + ' approaches the wyvern statue slowly.');        
        windowEvent.queueMessage(text:'They feel an energy, an aura from it...');        
        windowEvent.queueMessage(text:'It\'s as if the statue calls for them. Calling for judgement...');        
        windowEvent.queueAskBoolean(
          prompt: 'Place paw on statue?',
          onChoice::(which) {
            when(which == false) empty;

            windowEvent.queueMessage(text:whom.name + ' places their paw on the statue.');        
            
            // already exhausted
            when(location.data.hasPrayer == false) ::<= {
              windowEvent.queueMessage(text:'Nothing happens.');        
            }
            
            location.data.hasPrayer = false;
            windowEvent.queueMessage(text:'After a moment of silence, the statue hums gently.');        
            
            @:statChoices = [
              'HP',
              'AP',
              'ATK',
              'INT',
              'DEF',
              'LUK',
              'SPD',
              'DEX'
            ];

            // Good!
            
            when(world.data['interaction_base:pray-statue'] == empty || random.flipCoin()) ::<= {
              world.data['interaction_base:pray-statue'] = 'visited'
              windowEvent.queueMessage(text: 'The statue glows along with ' + whom.name + '.');
              windowEvent.queueMessage(text: whom.name + ' is met with a blessing.');
              
              
              @:ImprovementStyle = import(:'base/item/improvementstyle.mt');
              @:table = {};
              foreach(party.improvementStyles) ::(k, v) {
                table[v] = true;
              }
              
              @:styles = ImprovementStyle.getAllFiltered(::(value) <- table[value] != true);

              if (styles->size == 0) {
                windowEvent.queueChoices(
                  choices: [...statChoices]->map(to:::(value) <- value + ' (' + whom.stats.save()[value] + ')'),
                  prompt: 'Pick a base stat to improve.',
                  canCancel : false,
                  onChoice::(choice) {
                    @:oldStats = StatSet.new();
                    oldStats.load(serialized:whom.stats.save());
                    @:newState = whom.stats.save();
                    newState[statChoices[choice-1]] += 3;
                    whom.stats.load(serialized:newState);
                    
                    oldStats.printDiff(
                      other:whom.stats,
                      prompt: 'New stats: ' + whom.name
                    );
                  }
                );
              } else {
                @:style = random.pickArrayItem(:styles);
                windowEvent.queueMessage(
                  text: 'The party has acquired the improvement style \'' + style.name + '\'.'
                );
                party.improvementStyles->push(:style.id);
              }
            };    



            
            // bad!        
            windowEvent.queueMessage(text: 'The statue glows along with ' + whom.name + '.');
            windowEvent.queueMessage(text: whom.name + ' is met with a sudden burst of malevolent energy.');

            @:Entity = import(module:'base/entity.mt');
            @:Damage = import(module:'base/entity/damage.mt');

            @:statue = location.field.island.newInhabitant();
            statue.name = 'the Wyvern Statue';
            @:landed = whom.damage(
              attacker: statue,
              damage: Damage.new(
                amount: whom.hp - 1,
                damageType: Damage.TYPE.NEUTRAL,
                damageClass: Damage.CLASS.HP
              ),
              dodgeable : true,
              critical : false,
              exact: true
            );
            


          }
        );
      }

      windowEvent.queueMessage(text:'Who approaches the statue?');
      @:choices = [...world.party.members]->map(to:::(value) <- value.name);
      windowEvent.queueChoices(
        choices,
        prompt: 'Pick someone.',
        canCancel: true,
        onChoice::(choice) {
          when(choice == 0) empty;
          whom = world.party.members[choice-1];
          
          approach();
        }
      )
    }
  }
) 

Interaction.newEntry(
  data : {
    name : 'Enchant',
    id :  'base:enchant-once',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      
      when(location.data.enchant == empty) ::<= {
        windowEvent.queueMessage(text:'The enchant stand doesnt seem to be active anymore.');        
      };

      windowEvent.queueMessage(text:'The stand lights up as you approach.');        
      windowEvent.queueMessage(text:'The runes appear before you, but you cannot read them.');        
      windowEvent.queueMessage(text:'An abstract thought appears in your mind. It seems like this will enchant a single item.');        
      windowEvent.queueMessage(text:'The stand grants the enchantment: ' + location.data.enchant.name + ', which will add the following description to an item: "' + location.data.enchant.description +'"');        


        
        
      windowEvent.queueAskBoolean(
        prompt: 'Enchant?',
        onChoice::(which) {
          when(!which) empty;
          
          @:pickItem = import(module:'base/widgets/pickpartyitem.mt');
          pickItem(
            canCancel:true, 
            onGetPrompt::{
              return 'Enchant which?'
            },
            topWeight : 0.5,
            leftWeight : 0.5,
            filter::(value) <-
              value.base.hasTraits(:Item.TRAIT.CAN_HAVE_ENCHANTMENTS) && 
              value.enchantsCount < value.base.enchantLimit
            ,
            onPick::(item, equippedBy) {
              when(item == empty) empty;
              windowEvent.queueMessage(text:'This will add the enchant ' + location.data.enchant.name + ' to the ' + item.name + '. This change is permanent.');
              windowEvent.queueAskBoolean(
                prompt: 'Continue?',
                onChoice::(which) {
                  when(which == false) empty;
                  when (item.addEnchant(mod:location.data.enchant) == false)
                    windowEvent.queueMessage(text:'The ' + item.name + ' has reached its enchantment limit.');


                  world.accoladeIncrement(name:'enchantmentsReceived');
                  windowEvent.queueMessage(text:'The stand glows along with the item for a time before returning to normal.');
                  @oldStats;
                  @slot
                  @:whom = equippedBy;
                  breakpoint();
                  if (equippedBy != empty) ::<= {
                    oldStats = StatSet.new(state:equippedBy.stats.save());
                    slot = equippedBy.unequipItem(item, silent:true);
                  }
                  
                  
                  location.data.enchant = empty;
                  if (whom != empty) ::<= {
                    whom.equip(item, slot, silent:true);
                    breakpoint();
                    if (oldStats.isDiff(:whom.stats))
                      oldStats.printDiff(prompt: whom.name + ': enchanted ' + item.name, other:whom.stats);
                  }                  
                  windowEvent.jumpToTag(name:'pickItem', goBeforeTag: true, doResolveNext:true);
                }
              );
            }
          );          
        }
      );      

    }
  }
) 

Interaction.newEntry(
  data : {
    name : 'Loot',
    id :  'base:loot',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:Species = import(module:'base/entity/species.mt');
      @:world = import(module:'base/world.mt');
      @:items = [...location.inventory.items, ...location.inventory.loot];

      @:speakingGhost = location.ownedBy.isDead && location.ownedBy.species.hasNoTrait(:Species.TRAIT.NO_COMMON_SPEAK);

      when(items->size == 0) ::<= {
        windowEvent.queueMessage(text:location.ownedBy.name + '\'s body contained no items');
        if (speakingGhost)
          windowEvent.queueMessage(
            speaker: location.ownedBy.name,
            text: '"What, you don\'t remember? You looted my COLD and DEAD body already..."'
          )
      }      
      windowEvent.queueMessage(text:'The party looted the body...');
      
      // too cheeky? its not common 
      if (speakingGhost)
        windowEvent.queueMessage(
          speaker: location.ownedBy.name,
          text:random.pickArrayItem(:[
            '"Dude really. Looting me? I\'m like. Right here."',
            '"I guess I literally cannot stop you, so yeah, loot my body I guess."'
          ])
        );
      
      
      when(world.party.inventory.isFull) ::<= {
        windowEvent.queueMessage(text: '...but the party\'s inventory was full.');
      }
      
      lootget(items);      
      foreach(items)::(i, item) {
        world.party.inventory.add(item);
      }
      location.inventory.clear();
    }
  }
) 

Interaction.newEntry(
  data : {
    name : 'Bank...',
    id :  'base:bank',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      party.members[0].addEffect(
        from: party.members[0],
        id: 'base:access-bank',
        durationTurns:1
      );
    }
  }
) 

Interaction.newEntry(
  data : {
    name : 'Sleep',
    id :  'base:sleep',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');

      windowEvent.queueChoices(
        prompt: 'Sleep until...',
        choices : [
          'Dawn',
          'Early morning',
          'Morning',
          'Late morning',
          'Midday',
          'Afternoon',
          'Late afternoon',
          'Sunset',
          'Early evening',
          'Evening',
          'Late evening',
          'Midnight',
          'The dead hour',
          'The dead of the night',
        ],
        
        canCancel: true,
        onChoice ::(choice) {
          when(choice == 0) empty;
          
          @:until = choice-1;
          world.wait(until)
            
          windowEvent.queueMessage(
            text: 'The party sleeps...',
            renderable : {
              render ::{
                canvas.fill();
              }
            }
          )
          
          foreach(party.members) ::(k, v) {
            v.heal(amount:v.stats.HP);
          }
          
          windowEvent.queueMessage(
            text: 'The party feels refreshed.'
          );
        }
      );
    }
  }
) 

Interaction.newEntry(
  data : {
    name : 'Take',
    id :  'base:take',
    keepInteractionMenu : false,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
            
      when(world.party.inventory.isFull && location.inventory.items->size > 0) ::<= {
        windowEvent.queueMessage(text: '...but the party\'s inventory was full.');
      }
      
      if (location.inventory.items->size > 0) ::<= {
        lootget(items:location.inventory.items);      
        foreach(location.inventory.items)::(i, item) {
          world.party.inventory.add(item);
        }
      }
      
      if (location.inventory.gold > 0) ::<= {
        windowEvent.queueMessage(text:'The party found ' + g(g:location.inventory.gold) + '.');
        world.party.addGoldAnimated(amount:location.inventory.gold, onDone::{});  
      }
      location.inventory.clear();
      location.field.removeLocation(:location);
      
    }
  }
) 


Interaction.newEntry(
  data : {
    name : 'Describe',
    id :  'base:describe-item',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {  
      breakpoint();    
      when (location.inventory.items->size < 1) false;
      location.inventory.items[0].describe();
    }
  }
) 

Interaction.newEntry(
  data : {
    name : 'Quest Guild...',
    id :  'base:quest-guild',
    keepInteractionMenu : true,
    isAvailable ::(location, party) <- true,
    interact ::(location, party) {
      import(:'base/quest/guild.mt')(location, party);
    }
  }
) 



Interaction.newEntry(
  data : {
    name : 'Compete',
    id :  'base:compete',
    isAvailable ::(location, party) <- true,
    keepInteractionMenu : true,
    interact ::(location, party) {
    }
  }
)

/*
Interaction.newEntry(
  data : {
    name : 'Rune Research',
    id :  'base:sylvia-research',
    keepInteractionMenu : true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');

      when(world.storyFlags.data_locationsDiscovered <
         world.storyFlags.data_locationsNeeded) ::<= {
        when (world.storyFlags.data_locationsDiscovered == 0)
          windowEvent.queueMessage(speaker:'Sylvia', text: '"Don\'t forget to visit new locations with the runestone!"');

        windowEvent.queueMessage(speaker:'Sylvia', text: '"Hmmm according to the stone, I still need ' + (world.storyFlags.data_locationsNeeded - world.storyFlags.data_locationsDiscovered) + ' rune samples."');
      }
    }
  }
)  
 
Interaction.newEntry(
  data : {
    name : 'Tablet Trading',
    id :  'base:sylvia-tablet',
    keepInteractionMenu : true,
    interact ::(location, party) {
      @:world = import(module:'base/world.mt');
      @:tablets = world.party.inventory.items->filter(by:::(value) <- value.base.name->contains(key:'Tablet ('));
      
      when (tablets->keycount == 0) ::<= {
        windowEvent.queueMessage(speaker: 'Sylvia', text: '"No tablets, eh? They are pretty hard to come across. I\'ll be here for you when you have any though!"');
      }
      
      @:tabletNames = [...tablets]->map(to:::(value) <- value.name);
      @choice = windowEvent.queueChoicesNow(
        choices : tabletNames,
        prompt: 'Give which?',
        canCancel : true
      );
      when(choice == 0) empty;
      @:tablet = tablets[choice-1];
      
      when(windowEvent.queueAskBoolean(
        prompt: 'Give the ' + tablet.name + '?'
      ) == false) empty;
      
      world.party.inventory.remove(item:tablet);
      windowEvent.queueMessage(speaker: 'Sylvia', text: 'Let\'s see what this one says...');
      @item;
      
      
      match(tablet.name) {
        ('Tablet (Green)')::<= { 
        windowEvent.queueMessage(speaker: 'Sylvia', text: 
          random.pickArrayItem(list: [
            '"Seems to be a personal journal. It\'s stuff like this that reminds me how little we know about the day-to-day"',
            '"It\'s a .... shopping list? Wait no that can\'t be right.."',
            '"Some sort of ledger it seems like."',
            '"An inventory listing of some sort."',
          ])
        );
        
        windowEvent.queueMessage(speaker: 'Sylvia', text: '"Here! Thanks again."');
        item = Item.database.getRandomFiltered(filter:::(value) <- 
          value.name->contains(key:' Potion') ||
          value.name->contains(key:'Ingot')
        );
        },


        ('Tablet (Orange)')::<= {
        windowEvent.queueMessage(speaker: 'Sylvia', text: 
          random.pickArrayItem(list: [
            '"Seems to be a historical recounting, or some sort of official record..."',
          ])
        );
        
        windowEvent.queueMessage(speaker: 'Sylvia', text: '"Here! Thanks again."');
        item = Item.database.getRandomFiltered(filter:::(value) <- 
          value.traits & Item.TRAIT.WEAPON &&
          !value.isUnique
        );
        },


        ('Tablet (Red)')::<= {
        windowEvent.queueMessage(speaker: 'Sylvia', text: 
          random.pickArrayItem(list: [
            '"Oh wow. It seems to be some sort of religious text.."',
          ])
        );
        
        windowEvent.queueMessage(speaker: 'Sylvia', text: '"Here! Thanks again."');
        item = Item.database.getRandomFiltered(filter:::(value) <- 
          (value.traits & Item.TRAIT.WEAPON ||
           value.equipType == Item.TYPE.RING ||
           value.equipType == Item.TYPE.TRINKET) &&
          value.isUnique
        );
        }            
      
      }

      item = Item.new(base:item);          
      world.party.inventory.add(item);
      windowEvent.queueMessage(speaker:'', text:'The party received ' + correctA(word:item.name) + '!');
      
      
      
      
      
      
      
    }
  }
)    
*/
}

@:Interaction = Database.new(
  name : 'Wyvern.Interaction',
  statics : {
    Common : {get ::<- import(:'base/interaction/common.mt')},
    MenuEntry : {get ::<- import(:'base/interaction/menuentry.mt')}
    
  },
  attributes : {
    name : String,
    id : String,
    name : String,
    interact : Function,
    isAvailable : Function,
    keepInteractionMenu : Boolean
  },
  reset
);     
    

return Interaction;
