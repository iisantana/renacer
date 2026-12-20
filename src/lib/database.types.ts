export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[];

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: '17.2';
  };
  public: {
    Tables: {
      appointments: {
        Row: {
          client_id: string;
          client_note: string | null;
          created_at: string;
          ends_at: string;
          id: string;
          meeting_url: string | null;
          starts_at: string;
          status: Database['public']['Enums']['appointment_status'];
          trainer_id: string;
          trainer_note: string | null;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          client_id: string;
          client_note?: string | null;
          created_at?: string;
          ends_at: string;
          id?: string;
          meeting_url?: string | null;
          starts_at: string;
          status?: Database['public']['Enums']['appointment_status'];
          trainer_id: string;
          trainer_note?: string | null;
          updated_at?: string;
        };
        Update: {
          client_id?: string;
          client_note?: string | null;
          created_at?: string;
          ends_at?: string;
          id?: string;
          meeting_url?: string | null;
          starts_at?: string;
          status?: Database['public']['Enums']['appointment_status'];
          trainer_id?: string;
          trainer_note?: string | null;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'appointments_client_id_fkey';
            columns: ['client_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'appointments_trainer_id_fkey';
            columns: ['trainer_id'];
            isOneToOne: false;
            referencedRelation: 'trainer_profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      audit_log: {
        Row: {
          action: string;
          actor_id: string | null;
          created_at: string;
          entity: string;
          entity_id: string | null;
          id: number;
          metadata: NonNullable<Json>;
        };
        ComputedFields: never;
        Insert: {
          action: string;
          actor_id?: string | null;
          created_at?: string;
          entity: string;
          entity_id?: string | null;
          id?: never;
          metadata?: NonNullable<Json>;
        };
        Update: {
          action?: string;
          actor_id?: string | null;
          created_at?: string;
          entity?: string;
          entity_id?: string | null;
          id?: never;
          metadata?: NonNullable<Json>;
        };
        Relationships: [
          {
            foreignKeyName: 'audit_log_actor_id_fkey';
            columns: ['actor_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      body_measurements: {
        Row: {
          arm_cm: number | null;
          body_fat_pct: number | null;
          calf_cm: number | null;
          chest_cm: number | null;
          created_at: string;
          hips_cm: number | null;
          id: string;
          measured_on: string;
          recorded_by: string | null;
          thigh_cm: number | null;
          user_id: string;
          waist_cm: number | null;
          weight_kg: number | null;
        };
        ComputedFields: never;
        Insert: {
          arm_cm?: number | null;
          body_fat_pct?: number | null;
          calf_cm?: number | null;
          chest_cm?: number | null;
          created_at?: string;
          hips_cm?: number | null;
          id?: string;
          measured_on?: string;
          recorded_by?: string | null;
          thigh_cm?: number | null;
          user_id: string;
          waist_cm?: number | null;
          weight_kg?: number | null;
        };
        Update: {
          arm_cm?: number | null;
          body_fat_pct?: number | null;
          calf_cm?: number | null;
          chest_cm?: number | null;
          created_at?: string;
          hips_cm?: number | null;
          id?: string;
          measured_on?: string;
          recorded_by?: string | null;
          thigh_cm?: number | null;
          user_id?: string;
          waist_cm?: number | null;
          weight_kg?: number | null;
        };
        Relationships: [
          {
            foreignKeyName: 'body_measurements_recorded_by_fkey';
            columns: ['recorded_by'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'body_measurements_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      client_evaluations: {
        Row: {
          client_id: string;
          created_at: string;
          evaluated_on: string;
          id: string;
          next_steps: string | null;
          summary: string;
          trainer_id: string | null;
        };
        ComputedFields: never;
        Insert: {
          client_id: string;
          created_at?: string;
          evaluated_on?: string;
          id?: string;
          next_steps?: string | null;
          summary: string;
          trainer_id?: string | null;
        };
        Update: {
          client_id?: string;
          created_at?: string;
          evaluated_on?: string;
          id?: string;
          next_steps?: string | null;
          summary?: string;
          trainer_id?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: 'client_evaluations_client_id_fkey';
            columns: ['client_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'client_evaluations_trainer_id_fkey';
            columns: ['trainer_id'];
            isOneToOne: false;
            referencedRelation: 'trainer_profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      coach_guide_recipients: {
        Row: {
          client_id: string;
          created_at: string;
          guide_id: string;
        };
        ComputedFields: never;
        Insert: {
          client_id: string;
          created_at?: string;
          guide_id: string;
        };
        Update: {
          client_id?: string;
          created_at?: string;
          guide_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'coach_guide_recipients_client_id_fkey';
            columns: ['client_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'coach_guide_recipients_guide_id_fkey';
            columns: ['guide_id'];
            isOneToOne: false;
            referencedRelation: 'coach_guides';
            referencedColumns: ['id'];
          },
        ];
      };
      coach_guides: {
        Row: {
          archived_at: string | null;
          attachment_path: string | null;
          audience: Database['public']['Enums']['guide_audience'];
          body: string;
          category: Database['public']['Enums']['guide_category'];
          cover_path: string | null;
          created_at: string;
          id: string;
          published_at: string | null;
          summary: string;
          title: string;
          trainer_id: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          archived_at?: string | null;
          attachment_path?: string | null;
          audience?: Database['public']['Enums']['guide_audience'];
          body?: string;
          category?: Database['public']['Enums']['guide_category'];
          cover_path?: string | null;
          created_at?: string;
          id?: string;
          published_at?: string | null;
          summary?: string;
          title: string;
          trainer_id: string;
          updated_at?: string;
        };
        Update: {
          archived_at?: string | null;
          attachment_path?: string | null;
          audience?: Database['public']['Enums']['guide_audience'];
          body?: string;
          category?: Database['public']['Enums']['guide_category'];
          cover_path?: string | null;
          created_at?: string;
          id?: string;
          published_at?: string | null;
          summary?: string;
          title?: string;
          trainer_id?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'coach_guides_trainer_id_fkey';
            columns: ['trainer_id'];
            isOneToOne: false;
            referencedRelation: 'trainer_profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      conversations: {
        Row: {
          client_id: string;
          created_at: string;
          id: string;
          last_message_at: string | null;
          trainer_id: string;
        };
        ComputedFields: never;
        Insert: {
          client_id: string;
          created_at?: string;
          id?: string;
          last_message_at?: string | null;
          trainer_id: string;
        };
        Update: {
          client_id?: string;
          created_at?: string;
          id?: string;
          last_message_at?: string | null;
          trainer_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'conversations_client_id_fkey';
            columns: ['client_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'conversations_trainer_id_fkey';
            columns: ['trainer_id'];
            isOneToOne: false;
            referencedRelation: 'trainer_profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      equipment: {
        Row: {
          id: number;
          name: string;
          position: number;
          slug: string;
        };
        ComputedFields: never;
        Insert: {
          id?: never;
          name: string;
          position?: number;
          slug: string;
        };
        Update: {
          id?: never;
          name?: string;
          position?: number;
          slug?: string;
        };
        Relationships: [];
      };
      exercise_equipment: {
        Row: {
          equipment_id: number;
          exercise_id: string;
        };
        ComputedFields: never;
        Insert: {
          equipment_id: number;
          exercise_id: string;
        };
        Update: {
          equipment_id?: number;
          exercise_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'exercise_equipment_equipment_id_fkey';
            columns: ['equipment_id'];
            isOneToOne: false;
            referencedRelation: 'equipment';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'exercise_equipment_exercise_id_fkey';
            columns: ['exercise_id'];
            isOneToOne: false;
            referencedRelation: 'exercises';
            referencedColumns: ['id'];
          },
        ];
      };
      exercise_favorites: {
        Row: {
          created_at: string;
          exercise_id: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          exercise_id: string;
          user_id: string;
        };
        Update: {
          created_at?: string;
          exercise_id?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'exercise_favorites_exercise_id_fkey';
            columns: ['exercise_id'];
            isOneToOne: false;
            referencedRelation: 'exercises';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'exercise_favorites_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      exercise_secondary_muscles: {
        Row: {
          exercise_id: string;
          muscle_group_id: number;
        };
        ComputedFields: never;
        Insert: {
          exercise_id: string;
          muscle_group_id: number;
        };
        Update: {
          exercise_id?: string;
          muscle_group_id?: number;
        };
        Relationships: [
          {
            foreignKeyName: 'exercise_secondary_muscles_exercise_id_fkey';
            columns: ['exercise_id'];
            isOneToOne: false;
            referencedRelation: 'exercises';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'exercise_secondary_muscles_muscle_group_id_fkey';
            columns: ['muscle_group_id'];
            isOneToOne: false;
            referencedRelation: 'muscle_groups';
            referencedColumns: ['id'];
          },
        ];
      };
      exercises: {
        Row: {
          archived_at: string | null;
          common_mistakes: string[];
          created_at: string;
          created_by: string | null;
          description: string;
          difficulty: Database['public']['Enums']['experience_level'];
          id: string;
          image_path: string | null;
          instructions: string[];
          is_published: boolean;
          media_license: string | null;
          media_source: string | null;
          name: string;
          primary_muscle_group_id: number;
          safety_tips: string[];
          search_text: string | null;
          slug: string;
          technique: string;
          type: Database['public']['Enums']['exercise_type'];
          updated_at: string;
          video_path: string | null;
        };
        ComputedFields: never;
        Insert: {
          archived_at?: string | null;
          common_mistakes?: string[];
          created_at?: string;
          created_by?: string | null;
          description?: string;
          difficulty?: Database['public']['Enums']['experience_level'];
          id?: string;
          image_path?: string | null;
          instructions?: string[];
          is_published?: boolean;
          media_license?: string | null;
          media_source?: string | null;
          name: string;
          primary_muscle_group_id: number;
          safety_tips?: string[];
          search_text?: never;
          slug: string;
          technique?: string;
          type: Database['public']['Enums']['exercise_type'];
          updated_at?: string;
          video_path?: string | null;
        };
        Update: {
          archived_at?: string | null;
          common_mistakes?: string[];
          created_at?: string;
          created_by?: string | null;
          description?: string;
          difficulty?: Database['public']['Enums']['experience_level'];
          id?: string;
          image_path?: string | null;
          instructions?: string[];
          is_published?: boolean;
          media_license?: string | null;
          media_source?: string | null;
          name?: string;
          primary_muscle_group_id?: number;
          safety_tips?: string[];
          search_text?: never;
          slug?: string;
          technique?: string;
          type?: Database['public']['Enums']['exercise_type'];
          updated_at?: string;
          video_path?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: 'exercises_created_by_fkey';
            columns: ['created_by'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'exercises_primary_muscle_group_id_fkey';
            columns: ['primary_muscle_group_id'];
            isOneToOne: false;
            referencedRelation: 'muscle_groups';
            referencedColumns: ['id'];
          },
        ];
      };
      messages: {
        Row: {
          body: string;
          conversation_id: string;
          created_at: string;
          id: string;
          kind: Database['public']['Enums']['message_kind'];
          read_at: string | null;
          sender_id: string | null;
        };
        ComputedFields: never;
        Insert: {
          body: string;
          conversation_id: string;
          created_at?: string;
          id?: string;
          kind?: Database['public']['Enums']['message_kind'];
          read_at?: string | null;
          sender_id?: string | null;
        };
        Update: {
          body?: string;
          conversation_id?: string;
          created_at?: string;
          id?: string;
          kind?: Database['public']['Enums']['message_kind'];
          read_at?: string | null;
          sender_id?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: 'messages_conversation_id_fkey';
            columns: ['conversation_id'];
            isOneToOne: false;
            referencedRelation: 'conversations';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'messages_sender_id_fkey';
            columns: ['sender_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      muscle_groups: {
        Row: {
          id: number;
          name: string;
          position: number;
          slug: string;
        };
        ComputedFields: never;
        Insert: {
          id?: never;
          name: string;
          position?: number;
          slug: string;
        };
        Update: {
          id?: never;
          name?: string;
          position?: number;
          slug?: string;
        };
        Relationships: [];
      };
      notifications: {
        Row: {
          body: string;
          created_at: string;
          data: NonNullable<Json>;
          id: string;
          push_sent_at: string | null;
          read_at: string | null;
          title: string;
          type: Database['public']['Enums']['notification_type'];
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          body?: string;
          created_at?: string;
          data?: NonNullable<Json>;
          id?: string;
          push_sent_at?: string | null;
          read_at?: string | null;
          title: string;
          type: Database['public']['Enums']['notification_type'];
          user_id: string;
        };
        Update: {
          body?: string;
          created_at?: string;
          data?: NonNullable<Json>;
          id?: string;
          push_sent_at?: string | null;
          read_at?: string | null;
          title?: string;
          type?: Database['public']['Enums']['notification_type'];
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'notifications_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      payment_events: {
        Row: {
          error: string | null;
          event_id: string;
          processed_at: string | null;
          provider: Database['public']['Enums']['payment_provider'];
          received_at: string;
        };
        ComputedFields: never;
        Insert: {
          error?: string | null;
          event_id: string;
          processed_at?: string | null;
          provider: Database['public']['Enums']['payment_provider'];
          received_at?: string;
        };
        Update: {
          error?: string | null;
          event_id?: string;
          processed_at?: string | null;
          provider?: Database['public']['Enums']['payment_provider'];
          received_at?: string;
        };
        Relationships: [];
      };
      payments: {
        Row: {
          amount_clp: number;
          created_at: string;
          id: string;
          paid_at: string | null;
          provider: Database['public']['Enums']['payment_provider'];
          provider_payment_id: string | null;
          registered_by: string | null;
          status: Database['public']['Enums']['payment_status'];
          subscription_id: string;
          user_id: string | null;
        };
        ComputedFields: never;
        Insert: {
          amount_clp: number;
          created_at?: string;
          id?: string;
          paid_at?: string | null;
          provider: Database['public']['Enums']['payment_provider'];
          provider_payment_id?: string | null;
          registered_by?: string | null;
          status?: Database['public']['Enums']['payment_status'];
          subscription_id: string;
          user_id?: string | null;
        };
        Update: {
          amount_clp?: number;
          created_at?: string;
          id?: string;
          paid_at?: string | null;
          provider?: Database['public']['Enums']['payment_provider'];
          provider_payment_id?: string | null;
          registered_by?: string | null;
          status?: Database['public']['Enums']['payment_status'];
          subscription_id?: string;
          user_id?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: 'payments_registered_by_fkey';
            columns: ['registered_by'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'payments_subscription_id_fkey';
            columns: ['subscription_id'];
            isOneToOne: false;
            referencedRelation: 'subscriptions';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'payments_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      personal_records: {
        Row: {
          achieved_at: string;
          exercise_id: string;
          id: string;
          type: Database['public']['Enums']['record_type'];
          user_id: string;
          value: number;
          workout_id: string;
        };
        ComputedFields: never;
        Insert: {
          achieved_at: string;
          exercise_id: string;
          id?: string;
          type: Database['public']['Enums']['record_type'];
          user_id: string;
          value: number;
          workout_id: string;
        };
        Update: {
          achieved_at?: string;
          exercise_id?: string;
          id?: string;
          type?: Database['public']['Enums']['record_type'];
          user_id?: string;
          value?: number;
          workout_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'personal_records_exercise_id_fkey';
            columns: ['exercise_id'];
            isOneToOne: false;
            referencedRelation: 'exercises';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'personal_records_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'personal_records_workout_id_fkey';
            columns: ['workout_id'];
            isOneToOne: false;
            referencedRelation: 'workouts';
            referencedColumns: ['id'];
          },
        ];
      };
      profiles: {
        Row: {
          available_weekdays: number[];
          avatar_path: string | null;
          birth_date: string | null;
          created_at: string;
          experience_level: Database['public']['Enums']['experience_level'] | null;
          full_name: string;
          goal: Database['public']['Enums']['fitness_goal'] | null;
          height_cm: number | null;
          id: string;
          onboarding_completed_at: string | null;
          sex: string | null;
          training_preferences: string | null;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          available_weekdays?: number[];
          avatar_path?: string | null;
          birth_date?: string | null;
          created_at?: string;
          experience_level?: Database['public']['Enums']['experience_level'] | null;
          full_name?: string;
          goal?: Database['public']['Enums']['fitness_goal'] | null;
          height_cm?: number | null;
          id: string;
          onboarding_completed_at?: string | null;
          sex?: string | null;
          training_preferences?: string | null;
          updated_at?: string;
        };
        Update: {
          available_weekdays?: number[];
          avatar_path?: string | null;
          birth_date?: string | null;
          created_at?: string;
          experience_level?: Database['public']['Enums']['experience_level'] | null;
          full_name?: string;
          goal?: Database['public']['Enums']['fitness_goal'] | null;
          height_cm?: number | null;
          id?: string;
          onboarding_completed_at?: string | null;
          sex?: string | null;
          training_preferences?: string | null;
          updated_at?: string;
        };
        Relationships: [];
      };
      progress_photos: {
        Row: {
          created_at: string;
          id: string;
          pose: string;
          shared_with_trainer: boolean;
          storage_path: string;
          taken_on: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          id?: string;
          pose?: string;
          shared_with_trainer?: boolean;
          storage_path: string;
          taken_on?: string;
          user_id: string;
        };
        Update: {
          created_at?: string;
          id?: string;
          pose?: string;
          shared_with_trainer?: boolean;
          storage_path?: string;
          taken_on?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'progress_photos_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      push_tokens: {
        Row: {
          token: string;
          updated_at: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          token: string;
          updated_at?: string;
          user_id: string;
        };
        Update: {
          token?: string;
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'push_tokens_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      roles: {
        Row: {
          code: string;
          description: string;
        };
        ComputedFields: never;
        Insert: {
          code: string;
          description: string;
        };
        Update: {
          code?: string;
          description?: string;
        };
        Relationships: [];
      };
      routine_days: {
        Row: {
          id: string;
          name: string;
          notes: string | null;
          position: number;
          routine_version_id: string;
          weekday: number | null;
        };
        ComputedFields: never;
        Insert: {
          id?: string;
          name: string;
          notes?: string | null;
          position: number;
          routine_version_id: string;
          weekday?: number | null;
        };
        Update: {
          id?: string;
          name?: string;
          notes?: string | null;
          position?: number;
          routine_version_id?: string;
          weekday?: number | null;
        };
        Relationships: [
          {
            foreignKeyName: 'routine_days_routine_version_id_fkey';
            columns: ['routine_version_id'];
            isOneToOne: false;
            referencedRelation: 'routine_versions';
            referencedColumns: ['id'];
          },
        ];
      };
      routine_exercises: {
        Row: {
          exercise_id: string;
          id: string;
          instructions: string | null;
          position: number;
          reps_max: number | null;
          reps_min: number | null;
          rest_seconds: number;
          routine_day_id: string;
          suggested_weight_kg: number | null;
          target_seconds: number | null;
          target_sets: number;
          video_path: string | null;
        };
        ComputedFields: never;
        Insert: {
          exercise_id: string;
          id?: string;
          instructions?: string | null;
          position: number;
          reps_max?: number | null;
          reps_min?: number | null;
          rest_seconds?: number;
          routine_day_id: string;
          suggested_weight_kg?: number | null;
          target_seconds?: number | null;
          target_sets?: number;
          video_path?: string | null;
        };
        Update: {
          exercise_id?: string;
          id?: string;
          instructions?: string | null;
          position?: number;
          reps_max?: number | null;
          reps_min?: number | null;
          rest_seconds?: number;
          routine_day_id?: string;
          suggested_weight_kg?: number | null;
          target_seconds?: number | null;
          target_sets?: number;
          video_path?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: 'routine_exercises_exercise_id_fkey';
            columns: ['exercise_id'];
            isOneToOne: false;
            referencedRelation: 'exercises';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'routine_exercises_routine_day_id_fkey';
            columns: ['routine_day_id'];
            isOneToOne: false;
            referencedRelation: 'routine_days';
            referencedColumns: ['id'];
          },
        ];
      };
      routine_versions: {
        Row: {
          change_notes: string | null;
          created_at: string;
          created_by: string | null;
          id: string;
          published_at: string | null;
          routine_id: string;
          status: Database['public']['Enums']['version_status'];
          version_number: number;
        };
        ComputedFields: never;
        Insert: {
          change_notes?: string | null;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          published_at?: string | null;
          routine_id: string;
          status?: Database['public']['Enums']['version_status'];
          version_number: number;
        };
        Update: {
          change_notes?: string | null;
          created_at?: string;
          created_by?: string | null;
          id?: string;
          published_at?: string | null;
          routine_id?: string;
          status?: Database['public']['Enums']['version_status'];
          version_number?: number;
        };
        Relationships: [
          {
            foreignKeyName: 'routine_versions_created_by_fkey';
            columns: ['created_by'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'routine_versions_routine_id_fkey';
            columns: ['routine_id'];
            isOneToOne: false;
            referencedRelation: 'routines';
            referencedColumns: ['id'];
          },
        ];
      };
      routines: {
        Row: {
          archived_at: string | null;
          created_at: string;
          current_version_id: string | null;
          description: string;
          ends_on: string | null;
          estimated_minutes: number | null;
          goal: Database['public']['Enums']['fitness_goal'] | null;
          id: string;
          kind: Database['public']['Enums']['routine_kind'];
          level: Database['public']['Enums']['experience_level'] | null;
          owner_id: string | null;
          source_routine_id: string | null;
          starts_on: string | null;
          title: string;
          trainer_id: string | null;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          archived_at?: string | null;
          created_at?: string;
          current_version_id?: string | null;
          description?: string;
          ends_on?: string | null;
          estimated_minutes?: number | null;
          goal?: Database['public']['Enums']['fitness_goal'] | null;
          id?: string;
          kind?: Database['public']['Enums']['routine_kind'];
          level?: Database['public']['Enums']['experience_level'] | null;
          owner_id?: string | null;
          source_routine_id?: string | null;
          starts_on?: string | null;
          title: string;
          trainer_id?: string | null;
          updated_at?: string;
        };
        Update: {
          archived_at?: string | null;
          created_at?: string;
          current_version_id?: string | null;
          description?: string;
          ends_on?: string | null;
          estimated_minutes?: number | null;
          goal?: Database['public']['Enums']['fitness_goal'] | null;
          id?: string;
          kind?: Database['public']['Enums']['routine_kind'];
          level?: Database['public']['Enums']['experience_level'] | null;
          owner_id?: string | null;
          source_routine_id?: string | null;
          starts_on?: string | null;
          title?: string;
          trainer_id?: string | null;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'routines_current_version_fk';
            columns: ['id', 'current_version_id'];
            isOneToOne: false;
            referencedRelation: 'routine_versions';
            referencedColumns: ['routine_id', 'id'];
          },
          {
            foreignKeyName: 'routines_owner_id_fkey';
            columns: ['owner_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'routines_source_routine_id_fkey';
            columns: ['source_routine_id'];
            isOneToOne: false;
            referencedRelation: 'routines';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'routines_trainer_id_fkey';
            columns: ['trainer_id'];
            isOneToOne: false;
            referencedRelation: 'trainer_profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      subscription_plans: {
        Row: {
          benefits: string[];
          code: string;
          created_at: string;
          description: string;
          id: string;
          includes_chat: boolean;
          includes_custom_routine: boolean;
          includes_guides: boolean;
          is_active: boolean;
          name: string;
          period_months: number | null;
          position: number;
          price_clp: number;
          provider: Database['public']['Enums']['payment_provider'] | null;
          provider_product_id: string | null;
          sessions_per_period: number;
          tier: Database['public']['Enums']['plan_tier'];
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          benefits?: string[];
          code: string;
          created_at?: string;
          description?: string;
          id?: string;
          includes_chat?: boolean;
          includes_custom_routine?: boolean;
          includes_guides?: boolean;
          is_active?: boolean;
          name: string;
          period_months?: number | null;
          position?: number;
          price_clp: number;
          provider?: Database['public']['Enums']['payment_provider'] | null;
          provider_product_id?: string | null;
          sessions_per_period?: number;
          tier: Database['public']['Enums']['plan_tier'];
          updated_at?: string;
        };
        Update: {
          benefits?: string[];
          code?: string;
          created_at?: string;
          description?: string;
          id?: string;
          includes_chat?: boolean;
          includes_custom_routine?: boolean;
          includes_guides?: boolean;
          is_active?: boolean;
          name?: string;
          period_months?: number | null;
          position?: number;
          price_clp?: number;
          provider?: Database['public']['Enums']['payment_provider'] | null;
          provider_product_id?: string | null;
          sessions_per_period?: number;
          tier?: Database['public']['Enums']['plan_tier'];
          updated_at?: string;
        };
        Relationships: [];
      };
      subscriptions: {
        Row: {
          cancel_at_period_end: boolean;
          created_at: string;
          current_period_end: string | null;
          current_period_start: string | null;
          id: string;
          plan_id: string;
          price_clp: number;
          provider: Database['public']['Enums']['payment_provider'];
          provider_subscription_id: string | null;
          status: Database['public']['Enums']['subscription_status'];
          trainer_id: string | null;
          updated_at: string;
          user_id: string | null;
        };
        ComputedFields: never;
        Insert: {
          cancel_at_period_end?: boolean;
          created_at?: string;
          current_period_end?: string | null;
          current_period_start?: string | null;
          id?: string;
          plan_id: string;
          price_clp: number;
          provider: Database['public']['Enums']['payment_provider'];
          provider_subscription_id?: string | null;
          status?: Database['public']['Enums']['subscription_status'];
          trainer_id?: string | null;
          updated_at?: string;
          user_id?: string | null;
        };
        Update: {
          cancel_at_period_end?: boolean;
          created_at?: string;
          current_period_end?: string | null;
          current_period_start?: string | null;
          id?: string;
          plan_id?: string;
          price_clp?: number;
          provider?: Database['public']['Enums']['payment_provider'];
          provider_subscription_id?: string | null;
          status?: Database['public']['Enums']['subscription_status'];
          trainer_id?: string | null;
          updated_at?: string;
          user_id?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: 'subscriptions_plan_id_fkey';
            columns: ['plan_id'];
            isOneToOne: false;
            referencedRelation: 'subscription_plans';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'subscriptions_trainer_id_fkey';
            columns: ['trainer_id'];
            isOneToOne: false;
            referencedRelation: 'trainer_profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'subscriptions_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      trainer_availability: {
        Row: {
          end_time: string;
          id: string;
          start_time: string;
          trainer_id: string;
          weekday: number;
        };
        ComputedFields: never;
        Insert: {
          end_time: string;
          id?: string;
          start_time: string;
          trainer_id: string;
          weekday: number;
        };
        Update: {
          end_time?: string;
          id?: string;
          start_time?: string;
          trainer_id?: string;
          weekday?: number;
        };
        Relationships: [
          {
            foreignKeyName: 'trainer_availability_trainer_id_fkey';
            columns: ['trainer_id'];
            isOneToOne: false;
            referencedRelation: 'trainer_profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      trainer_clients: {
        Row: {
          client_id: string;
          client_label: string | null;
          created_at: string;
          ended_at: string | null;
          id: string;
          started_at: string | null;
          status: Database['public']['Enums']['link_status'];
          trainer_id: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          client_id: string;
          client_label?: string | null;
          created_at?: string;
          ended_at?: string | null;
          id?: string;
          started_at?: string | null;
          status?: Database['public']['Enums']['link_status'];
          trainer_id: string;
          updated_at?: string;
        };
        Update: {
          client_id?: string;
          client_label?: string | null;
          created_at?: string;
          ended_at?: string | null;
          id?: string;
          started_at?: string | null;
          status?: Database['public']['Enums']['link_status'];
          trainer_id?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'trainer_clients_client_id_fkey';
            columns: ['client_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'trainer_clients_trainer_id_fkey';
            columns: ['trainer_id'];
            isOneToOne: false;
            referencedRelation: 'trainer_profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      trainer_profiles: {
        Row: {
          avatar_path: string | null;
          bio: string | null;
          created_at: string;
          display_name: string;
          id: string;
          is_active: boolean;
          session_minutes: number;
          specialties: string[];
          timezone: string;
          updated_at: string;
        };
        ComputedFields: never;
        Insert: {
          avatar_path?: string | null;
          bio?: string | null;
          created_at?: string;
          display_name: string;
          id: string;
          is_active?: boolean;
          session_minutes?: number;
          specialties?: string[];
          timezone?: string;
          updated_at?: string;
        };
        Update: {
          avatar_path?: string | null;
          bio?: string | null;
          created_at?: string;
          display_name?: string;
          id?: string;
          is_active?: boolean;
          session_minutes?: number;
          specialties?: string[];
          timezone?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'trainer_profiles_id_fkey';
            columns: ['id'];
            isOneToOne: true;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      trainer_time_off: {
        Row: {
          ends_at: string;
          id: string;
          starts_at: string;
          trainer_id: string;
        };
        ComputedFields: never;
        Insert: {
          ends_at: string;
          id?: string;
          starts_at: string;
          trainer_id: string;
        };
        Update: {
          ends_at?: string;
          id?: string;
          starts_at?: string;
          trainer_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'trainer_time_off_trainer_id_fkey';
            columns: ['trainer_id'];
            isOneToOne: false;
            referencedRelation: 'trainer_profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      user_consents: {
        Row: {
          consent: Database['public']['Enums']['consent_type'];
          granted_at: string;
          id: number;
          policy_version: string;
          revoked_at: string | null;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          consent: Database['public']['Enums']['consent_type'];
          granted_at?: string;
          id?: never;
          policy_version: string;
          revoked_at?: string | null;
          user_id: string;
        };
        Update: {
          consent?: Database['public']['Enums']['consent_type'];
          granted_at?: string;
          id?: never;
          policy_version?: string;
          revoked_at?: string | null;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'user_consents_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      user_equipment: {
        Row: {
          equipment_id: number;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          equipment_id: number;
          user_id: string;
        };
        Update: {
          equipment_id?: number;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'user_equipment_equipment_id_fkey';
            columns: ['equipment_id'];
            isOneToOne: false;
            referencedRelation: 'equipment';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'user_equipment_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      user_preferences: {
        Row: {
          default_rest_seconds: number;
          notify_appointments: boolean;
          notify_guides: boolean;
          notify_messages: boolean;
          notify_progress: boolean;
          notify_routine_changes: boolean;
          notify_subscription: boolean;
          notify_workouts: boolean;
          theme: string;
          updated_at: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          default_rest_seconds?: number;
          notify_appointments?: boolean;
          notify_guides?: boolean;
          notify_messages?: boolean;
          notify_progress?: boolean;
          notify_routine_changes?: boolean;
          notify_subscription?: boolean;
          notify_workouts?: boolean;
          theme?: string;
          updated_at?: string;
          user_id: string;
        };
        Update: {
          default_rest_seconds?: number;
          notify_appointments?: boolean;
          notify_guides?: boolean;
          notify_messages?: boolean;
          notify_progress?: boolean;
          notify_routine_changes?: boolean;
          notify_subscription?: boolean;
          notify_workouts?: boolean;
          theme?: string;
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'user_preferences_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: true;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      user_roles: {
        Row: {
          granted_at: string;
          role: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          granted_at?: string;
          role: string;
          user_id: string;
        };
        Update: {
          granted_at?: string;
          role?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'user_roles_role_fkey';
            columns: ['role'];
            isOneToOne: false;
            referencedRelation: 'roles';
            referencedColumns: ['code'];
          },
          {
            foreignKeyName: 'user_roles_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
      workout_exercises: {
        Row: {
          completed_at: string | null;
          exercise_id: string;
          id: string;
          notes: string | null;
          position: number;
          routine_exercise_id: string | null;
          workout_id: string;
        };
        ComputedFields: never;
        Insert: {
          completed_at?: string | null;
          exercise_id: string;
          id?: string;
          notes?: string | null;
          position: number;
          routine_exercise_id?: string | null;
          workout_id: string;
        };
        Update: {
          completed_at?: string | null;
          exercise_id?: string;
          id?: string;
          notes?: string | null;
          position?: number;
          routine_exercise_id?: string | null;
          workout_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'workout_exercises_exercise_id_fkey';
            columns: ['exercise_id'];
            isOneToOne: false;
            referencedRelation: 'exercises';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'workout_exercises_routine_exercise_id_fkey';
            columns: ['routine_exercise_id'];
            isOneToOne: false;
            referencedRelation: 'routine_exercises';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'workout_exercises_workout_id_fkey';
            columns: ['workout_id'];
            isOneToOne: false;
            referencedRelation: 'workouts';
            referencedColumns: ['id'];
          },
        ];
      };
      workout_feedback: {
        Row: {
          author_id: string | null;
          body: string;
          created_at: string;
          id: string;
          workout_id: string;
        };
        ComputedFields: never;
        Insert: {
          author_id?: string | null;
          body: string;
          created_at?: string;
          id?: string;
          workout_id: string;
        };
        Update: {
          author_id?: string | null;
          body?: string;
          created_at?: string;
          id?: string;
          workout_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'workout_feedback_author_id_fkey';
            columns: ['author_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'workout_feedback_workout_id_fkey';
            columns: ['workout_id'];
            isOneToOne: false;
            referencedRelation: 'workouts';
            referencedColumns: ['id'];
          },
        ];
      };
      workout_sets: {
        Row: {
          completed_at: string | null;
          distance_m: number | null;
          duration_seconds: number | null;
          id: string;
          position: number;
          reps: number | null;
          rest_seconds: number | null;
          type: Database['public']['Enums']['set_type'];
          updated_at: string;
          weight_kg: number | null;
          workout_exercise_id: string;
        };
        ComputedFields: never;
        Insert: {
          completed_at?: string | null;
          distance_m?: number | null;
          duration_seconds?: number | null;
          id?: string;
          position: number;
          reps?: number | null;
          rest_seconds?: number | null;
          type?: Database['public']['Enums']['set_type'];
          updated_at?: string;
          weight_kg?: number | null;
          workout_exercise_id: string;
        };
        Update: {
          completed_at?: string | null;
          distance_m?: number | null;
          duration_seconds?: number | null;
          id?: string;
          position?: number;
          reps?: number | null;
          rest_seconds?: number | null;
          type?: Database['public']['Enums']['set_type'];
          updated_at?: string;
          weight_kg?: number | null;
          workout_exercise_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'workout_sets_workout_exercise_id_fkey';
            columns: ['workout_exercise_id'];
            isOneToOne: false;
            referencedRelation: 'workout_exercises';
            referencedColumns: ['id'];
          },
        ];
      };
      workouts: {
        Row: {
          created_at: string;
          finished_at: string | null;
          id: string;
          notes: string | null;
          paused_at: string | null;
          paused_seconds: number;
          routine_day_id: string | null;
          routine_id: string | null;
          routine_version_id: string | null;
          started_at: string;
          status: Database['public']['Enums']['workout_status'];
          title: string;
          updated_at: string;
          user_id: string;
        };
        ComputedFields: never;
        Insert: {
          created_at?: string;
          finished_at?: string | null;
          id?: string;
          notes?: string | null;
          paused_at?: string | null;
          paused_seconds?: number;
          routine_day_id?: string | null;
          routine_id?: string | null;
          routine_version_id?: string | null;
          started_at?: string;
          status?: Database['public']['Enums']['workout_status'];
          title: string;
          updated_at?: string;
          user_id: string;
        };
        Update: {
          created_at?: string;
          finished_at?: string | null;
          id?: string;
          notes?: string | null;
          paused_at?: string | null;
          paused_seconds?: number;
          routine_day_id?: string | null;
          routine_id?: string | null;
          routine_version_id?: string | null;
          started_at?: string;
          status?: Database['public']['Enums']['workout_status'];
          title?: string;
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: 'workouts_routine_day_id_fkey';
            columns: ['routine_day_id'];
            isOneToOne: false;
            referencedRelation: 'routine_days';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'workouts_routine_id_fkey';
            columns: ['routine_id'];
            isOneToOne: false;
            referencedRelation: 'routines';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'workouts_routine_version_id_fkey';
            columns: ['routine_version_id'];
            isOneToOne: false;
            referencedRelation: 'routine_versions';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'workouts_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
    };
    Views: {
      weight_summary: {
        Row: {
          current_measured_on: string | null;
          current_weight_kg: number | null;
          initial_measured_on: string | null;
          initial_weight_kg: number | null;
          user_id: string | null;
        };
        ComputedFields: never;
        Relationships: [
          {
            foreignKeyName: 'body_measurements_user_id_fkey';
            columns: ['user_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
        ];
      };
    };
    Functions: {
      copy_routine: {
        Args: { p_client_id?: string; p_source: string; p_title?: string };
        Returns: string;
      };
      finish_workout: {
        Args: { p_finished_at?: string; p_workout_id: string };
        Returns: Json;
      };
      last_performance: {
        Args: { p_exercise_id: string };
        Returns: {
          duration_seconds: number;
          finished_at: string;
          position: number;
          reps: number;
          type: Database['public']['Enums']['set_type'];
          weight_kg: number;
          workout_id: string;
        }[];
      };
      my_entitlements: { Args: Record<PropertyKey, never>; Returns: Json };
      publish_routine: {
        Args: { p_change_notes?: string; p_routine_id: string };
        Returns: string;
      };
      request_appointment: {
        Args: { p_note?: string; p_starts_at: string; p_trainer_id: string };
        Returns: string;
      };
      reschedule_appointment: {
        Args: { p_id: string; p_starts_at: string };
        Returns: undefined;
      };
      search_exercises: {
        Args: {
          p_difficulty?: Database['public']['Enums']['experience_level'];
          p_equipment?: string;
          p_limit?: number;
          p_muscle?: string;
          p_offset?: number;
          p_only_favorites?: boolean;
          p_query?: string;
          p_type?: Database['public']['Enums']['exercise_type'];
        };
        Returns: {
          archived_at: string | null;
          common_mistakes: string[];
          created_at: string;
          created_by: string | null;
          description: string;
          difficulty: Database['public']['Enums']['experience_level'];
          id: string;
          image_path: string | null;
          instructions: string[];
          is_published: boolean;
          media_license: string | null;
          media_source: string | null;
          name: string;
          primary_muscle_group_id: number;
          safety_tips: string[];
          search_text: string | null;
          slug: string;
          technique: string;
          type: Database['public']['Enums']['exercise_type'];
          updated_at: string;
          video_path: string | null;
        }[];
        SetofOptions: {
          from: '*';
          to: 'exercises';
          isOneToOne: false;
          isSetofReturn: true;
        };
      };
      set_appointment_status: {
        Args: {
          p_id: string;
          p_note?: string;
          p_status: Database['public']['Enums']['appointment_status'];
        };
        Returns: undefined;
      };
      start_routine_draft: { Args: { p_routine_id: string }; Returns: string };
      workout_summary: { Args: { p_workout_id: string }; Returns: Json };
    };
    Enums: {
      appointment_status:
        'requested' | 'confirmed' | 'rejected' | 'cancelled' | 'completed' | 'no_show';
      consent_type: 'terms' | 'personal_data' | 'health_data' | 'progress_photos';
      exercise_type:
        | 'dumbbell'
        | 'barbell'
        | 'machine'
        | 'cable'
        | 'bodyweight'
        | 'band'
        | 'functional'
        | 'cardio';
      experience_level: 'beginner' | 'intermediate' | 'advanced';
      fitness_goal:
        | 'fat_loss'
        | 'muscle_gain'
        | 'hypertrophy'
        | 'strength'
        | 'endurance'
        | 'toning'
        | 'maintenance'
        | 'general_conditioning';
      guide_audience: 'linked' | 'paid' | 'selected';
      guide_category: 'nutrition' | 'training' | 'recovery' | 'habits' | 'other';
      link_status: 'pending' | 'active' | 'paused' | 'ended';
      message_kind: 'text' | 'observation' | 'instruction';
      notification_type:
        | 'workout_pending'
        | 'routine_updated'
        | 'appointment_update'
        | 'new_feedback'
        | 'new_message'
        | 'subscription_expiring'
        | 'progress_reminder'
        | 'new_guide';
      payment_provider: 'google_play' | 'mercado_pago' | 'manual';
      payment_status: 'pending' | 'approved' | 'rejected' | 'refunded';
      plan_tier: 'free' | 'premium' | 'premium_plus';
      record_type: 'max_weight' | 'estimated_1rm' | 'max_reps' | 'max_session_volume';
      routine_kind: 'personal' | 'assigned' | 'template' | 'suggested';
      set_type: 'warmup' | 'working' | 'drop' | 'failure';
      subscription_status:
        'pending' | 'active' | 'past_due' | 'suspended' | 'cancelled' | 'expired';
      version_status: 'draft' | 'published';
      workout_status: 'in_progress' | 'paused' | 'completed' | 'discarded';
    };
    CompositeTypes: {
      [_ in never]: never;
    };
  };
};

type DatabaseWithoutInternals = Omit<Database, '__InternalSupabase'>;

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, 'public'>];

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema['Tables'] & DefaultSchema['Views'])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables'] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Views'])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables'] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Views'])[TableName] extends {
      Row: infer R;
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema['Tables'] & DefaultSchema['Views'])
    ? (DefaultSchema['Tables'] & DefaultSchema['Views'])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R;
      }
      ? R
      : never
    : never;

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    keyof DefaultSchema['Tables'] | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables']
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables'][TableName] extends {
      Insert: infer I;
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema['Tables']
    ? DefaultSchema['Tables'][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I;
      }
      ? I
      : never
    : never;

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    keyof DefaultSchema['Tables'] | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables']
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions['schema']]['Tables'][TableName] extends {
      Update: infer U;
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema['Tables']
    ? DefaultSchema['Tables'][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U;
      }
      ? U
      : never
    : never;

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    keyof DefaultSchema['Enums'] | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions['schema']]['Enums']
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions['schema']]['Enums'][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema['Enums']
    ? DefaultSchema['Enums'][DefaultSchemaEnumNameOrOptions]
    : never;

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    keyof DefaultSchema['CompositeTypes'] | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions['schema']]['CompositeTypes']
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions['schema']]['CompositeTypes'][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema['CompositeTypes']
    ? DefaultSchema['CompositeTypes'][PublicCompositeTypeNameOrOptions]
    : never;

export const Constants = {
  public: {
    Enums: {
      appointment_status: [
        'requested',
        'confirmed',
        'rejected',
        'cancelled',
        'completed',
        'no_show',
      ],
      consent_type: ['terms', 'personal_data', 'health_data', 'progress_photos'],
      exercise_type: [
        'dumbbell',
        'barbell',
        'machine',
        'cable',
        'bodyweight',
        'band',
        'functional',
        'cardio',
      ],
      experience_level: ['beginner', 'intermediate', 'advanced'],
      fitness_goal: [
        'fat_loss',
        'muscle_gain',
        'hypertrophy',
        'strength',
        'endurance',
        'toning',
        'maintenance',
        'general_conditioning',
      ],
      guide_audience: ['linked', 'paid', 'selected'],
      guide_category: ['nutrition', 'training', 'recovery', 'habits', 'other'],
      link_status: ['pending', 'active', 'paused', 'ended'],
      message_kind: ['text', 'observation', 'instruction'],
      notification_type: [
        'workout_pending',
        'routine_updated',
        'appointment_update',
        'new_feedback',
        'new_message',
        'subscription_expiring',
        'progress_reminder',
        'new_guide',
      ],
      payment_provider: ['google_play', 'mercado_pago', 'manual'],
      payment_status: ['pending', 'approved', 'rejected', 'refunded'],
      plan_tier: ['free', 'premium', 'premium_plus'],
      record_type: ['max_weight', 'estimated_1rm', 'max_reps', 'max_session_volume'],
      routine_kind: ['personal', 'assigned', 'template', 'suggested'],
      set_type: ['warmup', 'working', 'drop', 'failure'],
      subscription_status: ['pending', 'active', 'past_due', 'suspended', 'cancelled', 'expired'],
      version_status: ['draft', 'published'],
      workout_status: ['in_progress', 'paused', 'completed', 'discarded'],
    },
  },
} as const;
