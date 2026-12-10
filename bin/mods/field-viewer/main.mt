@:WyvernGate = import(:'wyvern-gate.mt');

@:windowEvent = WyvernGate.Core.WindowEvent
@:Field = WyvernGate.Map.Field
@:Landmark = WyvernGate.Map.Landmark
@:Item = WyvernGate.Item 

return { 
  onGameStartup ::{
  },

  onDatabaseStartup :: {

    WyvernGate.Scenario.database.newEntry(data:{
      name : 'Field Viewer',
      
      id: 'mod.dev.rasa.field-viewer:start',
      
      events : {
        // Called when first starting the scenario.
        onBegin ::(data) {
          data.entities = [];



          @:keyhome = Item.new(
            base: Item.database.find(id:'base:wyvern-key')
          );

          keyhome.setIslandGenTraits(
            nameHint:'', 
            levelHint:6,
            idHint: 'base:starting-island',
            tierHint: 0  
          )

          @:visitIsland = ::(island, field) {
          
          }


          WyvernGate.World.loadIsland(
            key:keyhome, 
            skipSave:true,
            onDone ::(island){

                WyvernGate.World.party.add(:WyvernGate.World.island.newInhabitant());
                WyvernGate.World.party.add(:WyvernGate.World.island.newInhabitant());

                @:allFields = Field.database.getAll()
                  ->map(::(value) <- value.id)
                allFields->sort(::(a, b) <- a < b);
                    
                windowEvent.queueChoices(
                  choices : allFields->map(::(value) <- Field.database.find(:value).name),
                  prompt: 'Pick a field to generate.',
                  onChoice::(choice) {
                    @:id = allFields[choice-1];
                    @:field = Landmark.new(
                      island,
                      base : Landmark.database.find(:id)
                    );
                    island.addLandmark(landmark:field);
                    @:area = island.map.getRandomArea();
                    island.map.setPointer(
                      x: area.x + (area.width/2)->floor,
                      y: area.y + (area.height/2)->floor
                    );
                    
                    island.travelMidworld();
                                     
                    //field.loadContent();
                    //@:p = field.getRandomEmptyPosition()
                    //field.map.setPointer(x:p.x, y:p.y);                   
                    //field.visit();
                    //field.travel();
                    
                    //WyvernGate.World.party.gainProfessionExp(exp:200);
                  }
                );
            }
          ); 
        },
        
        // Called when a new day starts
        onNewDay ::(data){},

        // Called when a file is loaded with this scenario 
        onResume ::(data){},
        
        // Called when a party member dies.
        onDeath ::(data, entity){}
      },

      skipName : true,
      everyoneIsAFriend: true,

      // List of interactions available when talking to an Entity.  
      // This is specifically when at a location owned by an Entity.
      interactionsPerson: [],

      // List of interactions when at a location.
      interactionsLocation: [],
      
      // List of interactions when at a field.
      interactionsField: [],
      
      // List of interactions available when simply walking around at 
      // either the field or island level.
      interactionsWalk : [
        WyvernGate.Interaction.Common.walk.check,
        WyvernGate.Interaction.Common.walk.party,
        WyvernGate.Interaction.Common.walk.quests,
        WyvernGate.Interaction.Common.walk.inventory,
        WyvernGate.Interaction.Common.walk.eatAMeal,
        WyvernGate.Interaction.Common.walk.wait      
      ],
      
      // List of interactions available when controlling the party 
      // in a battle.
      interactionsBattle : [
        WyvernGate.Interaction.Common.battle.attack,
        WyvernGate.Interaction.Common.battle.arts,
        WyvernGate.Interaction.Common.battle.check,
        WyvernGate.Interaction.Common.battle.item,
        WyvernGate.Interaction.Common.battle.wait,
        WyvernGate.Interaction.Common.battle.log,
      ],
      
      // List of general options available, such as quitting the game.
      interactionsOptions : [
        WyvernGate.Interaction.Common.options.save,
        WyvernGate.Interaction.Common.options.quickSave,
        WyvernGate.Interaction.Common.options.system,
        WyvernGate.Interaction.Common.options.quit,        
      ],


      // Function reserved for overriding database options. Good for database 
      // items that are specific to this scenario.
      databaseOverrides ::(){

      
      
      
      },
      // Whether to disable the hunger mechanic. Foods will still exist.
      ignoreHunger : false,

      // List of accolades (achievements) available when beating this scenario.
      accolades : [],
      
      // Text to display when completing the scenario that summarizes highlights 
      // of data that the player did. For example in "The Chosen" scenario, the 
      // number of knockouts is displayed.
      reportCard :: {
        return '';
      },

      experimental : true

    });    

  }
}
