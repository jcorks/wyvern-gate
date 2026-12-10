@:LoadableClass = import(module:'core/data/loadableclass.mt');
@:Location = import(:'base/map/location.mt');
@:Field = import(:'base/map/field.mt');
// Helper class for Locations that controls
// portal mechanics.
@:Portal = LoadableClass.create(
  name: 'Wyvern.Portal',
  items : {
    // list of chain items or empty.
    chainItems : empty,
    
    // cached linked portal id, used for identifying 
    // a corresponding portal.
    linkedPortalID : '',
        
    destinationWorldID: -1,
    
    // whether this was created by a use() [the initiator] or a linkEnd() [the reactor]
    isPortalExit : false,

    // ID of the field database item to link to
    id : '',
    
    // If this portal is a proxy, this is the location worldID of the 
    // portal its a proxy for.
    proxyTarget : -1,
    
    // field pointed to. only set by non-proxy
    field : empty
    
  },
  define::(this, state) {
    @location;
    
    // used as an intermediate for 
    // loading portals.
    @targetField = empty;
    
      
    @:setupField :: {
      @:island = location.field.island;
      if (targetField == empty)
        error(:'Target field should never be empty while setting up');

      targetField.loadContent();
      
      // now find corresponding linkedPortalID
      @:targetPortal = ::? {
        foreach(targetField.locations) ::(i, locationIter) {
          if (locationIter.data.linkedPortalID == state.linkedPortalID)
            send(:locationIter);
        }
      }
      
      when(targetPortal == empty)
        error(:'Portal field creation encountered an error: target portal in created field could not be found. this locations data.linkedPortalID must match one within the newly created field that this portal created.')
      

      state.destinationWorldID = targetPortal.worldID;
      
      targetPortal.data.linkedPortalFieldID = location.field.base.id;
      targetPortal.portal.linkEnd(
        locationWorldID : location.worldID
      )
    }          
    
    @:ensureFieldExists ::{
      if (targetField == empty) {
      
        // cached, lazily loaded
        when (state.destinationWorldID > -1) ::<= {
          targetField = location.field.island.findLocation(:state.destinationWorldID).field
        }
      
      

        // creator holds it.      
        @:field = Field.new(
          data : location.data.data,
          base : Field.database.find(:state.id)
        );  
        state.field = field;

        targetField = field;
      }
    }
    
  
    this.interface = {
      initialize ::(parent) {
        location = parent;
      },
      
      // parent -> location that owns this portal 
      // fieldID -> field database id for the id to create
      defaultLoad ::(parent, fieldID) {
        location = parent; 
        state.id = fieldID;
        state.linkedPortalID = location.data.linkedPortalID;

        if (state.linkedPortalID == empty || state.linkedPortalID->type != String)
          error(:'Portal.data must contain a linkedPortalID (String) to identify which portal location within the target the party should teleport to when teleporting.');
        
      },

      // adds a location to trigger portal resolving 
      // once it is done for this location.
      // This makes it so that the "other" portal 
      // will point to the same field as this portal
      addProxy::(other => Location.type) {
        if (other.base.id != 'base:portal')
          error(:'This is only relevant for base:portal locations');
        when (other.portal.proxyTarget != -1 && other.portal.proxyTarget != this.location.worldID)
          error(:'This portal is already chained with a different portal!');

        other.portal.proxyTarget = location.worldID;
        if (state.chainItems == empty)
          state.chainItems = [];
          
        state.chainItems->push(:other.worldID);
      },
      
      
      // The location tethered to this portal (the endpoint of the portal)
      // It can be "retethered" by setting this value to either a valid world ID 
      // or -1, which will reissue a new field and destination. Note that the linkedPortalID 
      // needs to still exist properly.
      destinationWorldID :{
        get ::<-  state.destinationWorldID,
        set ::(value) <- state.destinationWorldID = value
      },
      
      destinationFieldDatabaseID : {
        get ::<- state.id
      },

      // while naturally done when use() is used, this will 
      // ensure the loaded Field destination exists.
      loadField ::{
        @:world = import(module:'base/world.mt');
        when(state.proxyTarget != -1)
          world.island.findLocation(:state.proxyTarget).portal.loadField();
          

        ensureFieldExists()
        targetField.loadContent();
        if (state.destinationWorldID == -1) ::<= {
          if (state.chainItems != empty) ::<= {
            foreach(state.chainItems) ::(k, v) {
              @:loc = location.field.island.findLocation(:v);
              loc.portal.linkChain(:targetField);
            }
          }
          setupField();
        }
      },

      use ::(skipAnimation, onLoad, onReady) {
        @:world = import(module:'base/world.mt');
        when(state.proxyTarget != -1)
          world.island.findLocation(:state.proxyTarget).portal.use(
            skipAnimation,
            onLoad,
            onReady
          );
      
        @:Field = import(module:'base/map/field.mt');

        ensureFieldExists()
    
        @:currentField = world.field
        
        targetField.visit();
        targetField.travel(
          startAnimationRenderable : currentField.map,
          skipAnimation, 
          onLoad ::(field) { 
            this.loadField();
          
            // find referred to field
            @:target = ::? {  
            
              @:island = location.field.island; 
              foreach([...island.fields, island.midmap]) ::(k, field) {
                foreach(field.locations) ::(k, loc) {
                  when(loc == location) empty;
                  if (location.portal.destinationWorldID == loc.worldID)
                    send(:loc);
                }
              }
            }
            
            when(target == empty)
              error(:'Portal\'s target could not be found.');        

            target.field.map.setPointer(
              x : target.x,
              y : target.y
            )
                        
            if (onLoad) onLoad();
            

          },
          onReady
        )      
      },
      
      
      
      
      
      
      // non-stable private use 
      
      linkEnd ::(locationWorldID) {
        state.isPortalExit = true;
        @:loc = location.field.island.findLocation(:locationWorldID);
        if (loc == empty)
          error(:'linkEnd() received a worldID for a location that either doesnt exist or is not within the island.');
        targetField = loc.field;
        state.destinationWorldID = locationWorldID
      },

      linkChain ::(field) {
        targetField = field;
        setupField();
      },
      
      proxyTarget : {
        set ::(value) <- state.proxyTarget = value,
        get :: <- state.proxyTarget
      }
    }
  }
)

return Portal;

