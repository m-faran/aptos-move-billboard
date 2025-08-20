module billboard_address::billboard {
    use std::error;
    use std::signer;
    use std::string::{String};
    use aptos_framework::event;
    use aptos_framework::timestamp;

    const ENOT_OWNER: u64 = 1;

    const MAX_MESSAGES: u64 = 5;

    struct Billboard has key {
        messages: vector<Message>,
        oldest_index: u64
    }

    struct Message has store, copy, drop {
        sender: address,
        message: String,
        added_at: u64
    }

    #[event]
    struct MessageAdded has drop, store {
        sender: address,
        message: String,
        added_at: u64
    }

    fun init_module(owner: &signer) {
        move_to(owner, Billboard { messages: vector[], oldest_index: 0 })
    }

    public entry fun add_message(sender: &signer, message: String) acquires Billboard {
        let message = Message {
            sender: signer::address_of(sender),
            message,
            added_at: timestamp::now_seconds()
        };

        event::emit(MessageAdded {
            sender: message.sender,
            message: message.message,
            added_at: message.added_at
        });

        let billboard = &mut Billboard[@billboard_address];

        if(billboard.messages.length() < MAX_MESSAGES) {
            billboard.messages.push_back(message);
            return
        };

        *billboard.messages.borrow_mut(billboard.oldest_index) = message;
        billboard.oldest_index = (billboard.oldest_index + 1) % MAX_MESSAGES;
    }

    public entry fun clear(owner: &signer) acquires Billboard {
        only_owner(owner);

        let billboard = &mut Billboard[@billboard_address];

        billboard.messages = vector[];
        billboard.oldest_index = 0;
    }

    inline fun only_owner(owner: &signer) {
        assert!(signer::address_of(owner) == @billboard_address, error::permission_denied(ENOT_OWNER));
    }

    #[view]
    public fun get_messages(): vector<Message> acquires Billboard {
        let billboard = &mut Billboard[@billboard_address];

        let messages = vector[];
        billboard.messages.for_each(|m| messages.push_back(m));

        messages.rotate(billboard.oldest_index);

        messages
    }
} 