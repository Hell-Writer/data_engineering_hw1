create table if not exists anime_images (
    image_id text primary key,
    category text not null,
    rating text,
    image_url text not null,
    anime_title text,
    character_name text,
    source_url text,
    artist_username text,
    copyright text,
    loaded_at timestamptz not null default now()
);

create table if not exists anime_tags (
    tag_id bigint generated always as identity primary key,
    tag_name text not null unique
);

create table if not exists images_to_tags (
    id bigint generated always as identity primary key,
    image_id text not null
        references anime_images (image_id)
        on delete cascade,
    tag_name text not null
        references anime_tags (tag_name)
        on delete cascade,
    unique (image_id, tag_name)
);
