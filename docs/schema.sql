CREATE TABLE branches(
    branch_id SERIAL PRIMARY KEY,
    code TEXT NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    is_main BOOLEAN  NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- Only one branch can be the main office.
CREATE UNIQUE INDEX one_main_office ON branches (is_main) WHERE is_main;

CREATE TABLE staff(
    staff_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL REFERENCES branches(branch_id),
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL CHECK(role IN ('registrar','manager','admin')),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE drivers(
    driver_id SERIAL PRIMARY KEY,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    password_hash TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE run(
    run_id SERIAL PRIMARY KEY,
    driver_id INT NOT NULL REFERENCES drivers(driver_id),
    started_at TIMESTAMPTZ NOT NULL,
    ended_at TIMESTAMPTZ 
);

CREATE TABLE  items(
    item_id SERIAL PRIMARY KEY,
    reference TEXT NOT NULL UNIQUE,
    from_branch INT NOT NULL REFERENCES branches(branch_id),
    to_branch INT NOT NULL REFERENCES branches(branch_id),
    registered_by INT NOT NULL REFERENCES staff(staff_id),
    sender_name TEXT NOT NULL,
    sender_contact TEXT NOT NULL,
    recipient_name TEXT NOT NULL,
    recipient_contact TEXT NOT NULL,
    priority TEXT NOT NULL CHECK(priority IN ('normal', 'urgent')),
    registered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT item_goes_somewhere_else CHECK (from_branch <> to_branch)
);

CREATE TABLE notification(
    notification_id SERIAL PRIMARY KEY,
    item_id INT NOT NULL REFERENCES items(item_id),
    to_branch_id INT NOT NULL REFERENCES branches(branch_id),
    type TEXT NOT NULL CHECK (type IN ('arrived', 'received', 'refused', 'returned')),
    message TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    sent_at TIMESTAMPTZ 
);

CREATE TABLE run_stop (
    run_stop_id SERIAL PRIMARY KEY,
    run_id INT NOT NULL REFERENCES run(run_id),
    branch_id INT NOT NULL REFERENCES branches(branch_id),
    stop_order INT NOT NULL,
    arrived_at TIMESTAMPTZ,
    UNIQUE(run_id, stop_order)
);

CREATE TABLE driver_locations (
    location_id SERIAL PRIMARY KEY,
    driver_id INT NOT NULL REFERENCES drivers(driver_id),
    run_id INT NOT NULL REFERENCES run(run_id),
    longitude DOUBLE PRECISION NOT NULL check(longitude BETWEEN -180 AND 180),
    latitude DOUBLE PRECISION NOT NULL check(latitude BETWEEN -90 AND 90),
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE events (
    event_id SERIAL PRIMARY KEY,
    item_id INT NOT NULL REFERENCES items(item_id),
    branch_id INT NOT NULL REFERENCES branches(branch_id),
    staff_id INT REFERENCES staff(staff_id),
    driver_id INT REFERENCES drivers(driver_id),
    run_id INT REFERENCES run(run_id),
    event_type TEXT NOT NULL CHECK(event_type IN ('registered', 'cancelled', 'collected', 'dropped_at_hub',
        'received', 'refused', 'returned', 'recalled')),
    reason TEXT CHECK (reason IN ('wrong_branch', 'damaged', 'opened', 'recalled')),
    note TEXT,
    occurred_at TIMESTAMPTZ NOT NULL,

    -- A driver event must say which driver and which run.
    CONSTRAINT driver_event_needs_driver_and_run CHECK (
        event_type NOT IN ('collected', 'dropped_at_hub')
        OR (driver_id IS NOT NULL AND run_id IS NOT NULL)
    ),
    -- Every other event is done by a registrar.
    CONSTRAINT registrar_event_needs_staff CHECK (
        event_type IN ('collected', 'dropped_at_hub')
        OR staff_id IS NOT NULL
    ),
    -- A refusal must have a reason. Nothing else may have one.
    CONSTRAINT only_refusal_has_reason CHECK (
        (event_type = 'refused') = (reason IS NOT NULL)
    )
);