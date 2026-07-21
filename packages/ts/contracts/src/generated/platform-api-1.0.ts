// DO NOT EDIT MANUALLY. Generated from contracts/openapi/platform-api-1.0.yaml by tools/scripts/generate.mjs.
export interface paths {
    "/v1/card-combinations/resolve": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Phân giải tổ hợp thẻ */
        post: operations["resolveCardCombination"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/card-masters": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Tạo Card Master draft */
        post: operations["createCardMaster"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/card-masters/{cardMasterId}/submit-review": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Gửi Card Master sang review */
        post: operations["submitCardMasterReview"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/catalog": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Xem danh mục đã phát hành */
        get: operations["listCatalog"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/child-profiles": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Tạo hồ sơ trẻ tối thiểu */
        post: operations["createChildProfile"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/content-packs/{packId}/manifest": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Lấy manifest pack ngoại tuyến */
        get: operations["getContentPackManifest"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/dynamic-episodes/{episodeId}/generations": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Tạo job sinh/renderepisode */
        post: operations["generateDynamicEpisode"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/entitlements": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Liệt kê quyền đang có */
        get: operations["listEntitlements"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Tạo gia đình */
        post: operations["createFamily"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/generation-jobs/{jobId}": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Xem trạng thái job */
        get: operations["getGenerationJob"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/generation-jobs/{jobId}/cancel": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Hủy job khi còn cho phép */
        post: operations["cancelGenerationJob"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/orders": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Tạo đơn hàng */
        post: operations["createOrder"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/packs/activate": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Kích hoạt pack bằng mã riêng */
        post: operations["activatePack"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/payments/payos/webhook": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Nhận webhook payOS có chữ ký */
        post: operations["receivePayOSWebhook"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/physical-editions/{editionId}/proofs": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Sinh proof thẻ vật lý */
        post: operations["buildPhysicalProof"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/privacy/requests": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Tạo yêu cầu quyền dữ liệu */
        post: operations["createPrivacyRequest"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/releases": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Tạo release draft */
        post: operations["createRelease"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/releases/{releaseId}/approve": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Phê duyệt release - human only */
        post: operations["approveRelease"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/releases/{releaseId}/publish": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Thực thi phát hành đã được duyệt */
        post: operations["publishRelease"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/releases/{releaseId}/rollback": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Rollback release */
        post: operations["rollbackRelease"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/reviews": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Ghi quyết định review có thẩm quyền */
        post: operations["createReviewDecision"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/sessions": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Bắt đầu phiên chơi-học */
        post: operations["createSession"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/sessions/{sessionId}/events": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Ghi sự kiện phiên tối thiểu */
        post: operations["appendSessionEvent"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/support/tickets": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Tạo yêu cầu hỗ trợ */
        post: operations["createSupportTicket"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/topics": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Tạo topic nội bộ */
        post: operations["createTopic"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/twin-manifests/{twinId}/validate": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Chạy Twin Validation */
        post: operations["validateTwinManifest"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/visual-briefs/{visualBriefId}/generations": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Tạo job sinh ảnh */
        post: operations["generateVisualCandidates"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/visual-masters/{visualMasterId}/derivatives": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Sinh derivative xác định */
        post: operations["buildVisualDerivatives"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
}
export type webhooks = Record<string, never>;
export interface components {
    schemas: {
        card_master: components["schemas"]["card-master.schema"];
        /** CardMaster */
        "card-master.schema": {
            age_bands: ("0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS")[];
            approved_at?: string | null;
            approved_by?: string | null;
            card_master_id: string;
            caregiver_principles?: string[];
            content_summary_vi?: string;
            /** Format: date-time */
            created_at: string;
            created_by?: string;
            development_domains: ("PHYSICAL" | "COGNITIVE" | "LANGUAGE_COMMUNICATION" | "SOCIAL_EMOTIONAL" | "AESTHETIC_CREATIVE")[];
            evidence_ids?: string[];
            names: {
                en: string;
                regional_variants?: string[];
                vi: string;
            };
            payload_hash?: string;
            safety_tags?: string[];
            stable_code: string;
            /** @enum {string} */
            status: "DRAFT" | "REVIEW_REQUIRED" | "APPROVED" | "STAGING" | "RELEASED" | "SUSPENDED" | "RETIRED";
            topic_codes?: string[];
            /** @enum {string} */
            truth_scope: "DEFINITIONAL" | "TYPICAL" | "POSSIBLE" | "CONDITIONAL" | "CONTEXTUAL" | "IMAGINARY" | "NOT_APPLICABLE";
            /** @enum {string} */
            type: "ENTITY" | "ACTION" | "ATTRIBUTE" | "STATE" | "RELATION" | "EVENT" | "PROCESS" | "SEQUENCE" | "SOCIAL_SITUATION" | "STORY" | "SYMBOL" | "IMAGINATION";
            version: string;
        };
        content_pack_manifest: components["schemas"]["content-pack-manifest.schema"];
        /** OfflineContentPackManifest */
        "content-pack-manifest.schema": {
            files: {
                media_type: string;
                path: string;
                sha256: string;
                size_bytes: number;
            }[];
            /** Format: date-time */
            generated_at: string;
            min_app_version: string;
            pack_id: string;
            release_id: string;
            signature: {
                /** @enum {string} */
                algorithm: "ED25519";
                key_id: string;
                value: string;
            };
            version: string;
        };
        dynamic_episode: components["schemas"]["dynamic-episode.schema"];
        /** DynamicEpisode */
        "dynamic-episode.schema": {
            age_bands: ("0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS")[];
            asset_id: string;
            checksum?: string;
            /** @enum {string} */
            delivery: "VIDEO" | "LOTTIE" | "RIVE" | "THREE_D" | "STATIC_SEQUENCE";
            episode_id: string;
            event_id: string;
            handoff: {
                caregiver_prompt_en?: string;
                caregiver_prompt_vi: string;
                real_world_activity_id: string;
                /** @enum {string} */
                screen_state: "STATIC_FRAME" | "DIMMED" | "AUDIO_ONLY";
            };
            language_assets: {
                audio_asset_id: string;
                /** @enum {string} */
                language: "vi" | "en";
                text: string;
            }[];
            /** @constant */
            no_autoplay: true;
            release_id?: string | null;
            /** @enum {string} */
            status: "DRAFT" | "REVIEW_REQUIRED" | "APPROVED" | "STAGING" | "RELEASED" | "SUSPENDED" | "RETIRED";
            version: string;
        };
        entitlement: components["schemas"]["entitlement.schema"];
        /** Entitlement */
        "entitlement.schema": {
            /** Format: uuid */
            account_id: string;
            entitlement_id: string;
            /** @enum {string} */
            entitlement_type: "OWNED_DIGITAL_CORE" | "OWNED_PHYSICAL_TWIN" | "SUBSCRIPTION_LIBRARY" | "TRIAL_ACCESS" | "SCHOOL_LICENSE" | "CAREGIVER_SHARED_ACCESS";
            expires_at?: string | null;
            /** Format: date-time */
            granted_at: string;
            resource_id: string;
            /** @enum {string} */
            source: "PURCHASE" | "PACK_ACTIVATION" | "SUBSCRIPTION" | "GIFT" | "SCHOOL_ASSIGNMENT" | "ADMIN_ADJUSTMENT";
            source_reference?: string;
            /** @enum {string} */
            status: "PENDING" | "ACTIVE" | "SUSPENDED" | "EXPIRED" | "REFUNDED" | "REVOKED";
        };
        generation_job: components["schemas"]["generation-job.schema"];
        /** MediaGenerationJob */
        "generation-job.schema": {
            actual_cost_usd?: number;
            budget_limit_usd: number;
            candidate_count: number;
            /** Format: uuid */
            correlation_id?: string;
            /** Format: date-time */
            created_at: string;
            estimated_cost_usd?: number;
            generation_job_id: string;
            idempotency_key: string;
            /** @enum {string} */
            job_type: "IMAGE" | "VIDEO" | "AUDIO" | "DERIVATIVE" | "PREPRESS";
            /** @enum {string} */
            provider_policy: "PRIMARY_ONLY" | "PRIMARY_WITH_FALLBACK" | "MANUAL_PROVIDER_SELECTION";
            /** @enum {string} */
            status: "CREATED" | "QUEUED" | "SUBMITTED" | "GENERATING" | "DOWNLOADING" | "AUTOMATED_QA" | "HUMAN_REVIEW" | "APPROVED" | "REJECTED" | "FAILED" | "CANCELLED" | "BUDGET_BLOCKED";
            subject_id: string;
        };
        motion_spec: components["schemas"]["motion-spec.schema"];
        /** MotionSpec */
        "motion-spec.schema": {
            camera: {
                framing: string;
                movement: string;
            };
            /** @enum {string} */
            delivery_policy: "GENERATIVE_VIDEO" | "DETERMINISTIC_2D" | "LOTTIE_MOTION" | "RIVE_INTERACTIVE" | "THREE_D_RENDER" | "STATIC_SEQUENCE";
            duration_seconds: number;
            end_state: {
                [key: string]: string | number | boolean | null;
            };
            event_id: string;
            forbidden: string[];
            motion_spec_id: string;
            phases: {
                hold_ms?: number;
                name: string;
                observable_cue: string;
                order: number;
            }[];
            /** @constant */
            review_required?: true;
            safety_note_vi?: string;
            start_state: {
                [key: string]: string | number | boolean | null;
            };
            /** @enum {string} */
            status: "DRAFT" | "REVIEW_REQUIRED" | "APPROVED" | "STAGING" | "RELEASED" | "SUSPENDED" | "RETIRED";
            version: string;
        };
        physical_card: components["schemas"]["physical-card.schema"];
        /** PhysicalCardEdition */
        "physical-card.schema": {
            /** @enum {string} */
            activation_mode: "PRIVATE_PACK_CODE" | "ACCOUNT_PURCHASE" | "SCHOOL_LICENSE";
            artwork: {
                back_asset_id: string;
                front_asset_id: string;
                proof_asset_id: string;
            };
            card_master_id: string;
            compatibility: {
                max_digital_release_exclusive: string;
                min_digital_release: string;
            };
            edition: string;
            manufacturing: {
                bleed_mm: number;
                corner_radius_mm: number;
                height_mm: number;
                material_spec_id: string;
                width_mm: number;
            };
            physical_card_id: string;
            public_identifier: {
                /** @enum {string} */
                type: "QR" | "DATA_MATRIX";
                value: string;
            };
            /** @enum {string} */
            status: "DESIGN" | "PREFLIGHTED" | "PROOFED" | "TESTED" | "APPROVED_FOR_PRODUCTION" | "IN_PRODUCTION" | "RELEASED" | "SUSPENDED" | "RECALLED" | "RETIRED";
        };
        release_manifest: components["schemas"]["release-manifest.schema"];
        /** ReleaseManifest */
        "release-manifest.schema": {
            /** Format: date-time */
            approved_at: string;
            approved_by: string;
            content_gate_passed?: boolean;
            items: {
                item_id: string;
                /** @enum {string} */
                item_type: "CARD_MASTER" | "VISUAL_MASTER" | "DYNAMIC_EPISODE" | "PHYSICAL_EDITION" | "CONTENT_PACK" | "POLICY";
                sha256: string;
                version: string;
            }[];
            legal_gate_passed?: boolean;
            published_at: string | null;
            release_id: string;
            rollback_target: string | null;
            security_gate_passed?: boolean;
            /** @enum {string} */
            status: "DRAFT" | "REVIEW_REQUIRED" | "APPROVED" | "PUBLISHING" | "PUBLISHED" | "ROLLED_BACK" | "SUSPENDED";
            version: string;
        };
        review_decision: components["schemas"]["review-decision.schema"];
        /** HumanReviewDecision */
        "review-decision.schema": {
            /** Format: date-time */
            decided_at: string;
            /** @enum {string} */
            decision: "APPROVE" | "REJECT" | "REQUEST_REVISION" | "SUSPEND";
            expected_version: number;
            notes?: string;
            reason_codes?: string[];
            review_id: string;
            /** Format: uuid */
            reviewer_id: string;
            reviewer_role: string;
            subject_id: string;
            /** @enum {string} */
            subject_type: "CARD_MASTER" | "VISUAL_CANDIDATE" | "VISUAL_MASTER" | "MOTION_CANDIDATE" | "DYNAMIC_EPISODE" | "PHYSICAL_PROOF" | "TWIN_MANIFEST" | "RELEASE" | "SAFETY_CLAIM";
        };
        session_event: components["schemas"]["session-event.schema"];
        session_plan: components["schemas"]["session-plan.schema"];
        /** PlayLearnSessionEvent */
        "session-event.schema": {
            /** @enum {string} */
            event_type: "SESSION_STARTED" | "CARD_RECOGNIZED" | "COMBINATION_RESOLVED" | "EPISODE_STARTED" | "EPISODE_COMPLETED" | "SCREEN_HANDOFF_TRIGGERED" | "REAL_WORLD_PLAY_CONFIRMED" | "CAREGIVER_CONTINUE" | "CAREGIVER_CHANGE" | "CAREGIVER_STOP" | "OFFLINE_FALLBACK_USED" | "TECHNICAL_ERROR" | "SESSION_COMPLETED";
            /** Format: date-time */
            occurred_at: string;
            payload: {
                [key: string]: unknown;
            };
            session_event_id: string;
            session_id: string;
            /** @enum {string} */
            source: "FAMILY_APP" | "CORE_API" | "CAREGIVER";
        };
        /** PlayLearnSessionPlan */
        "session-plan.schema": {
            /** @enum {string} */
            age_band: "0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS";
            caregiver_invitation: string;
            /** @enum {string} */
            duration_profile: "TWO_TO_THREE_MIN" | "FIVE_MIN" | "TEN_MIN";
            dynamic_episode: string | null;
            expansion_options?: string[];
            handoff_activity: string;
            /** @enum {string} */
            language_mode: "VI" | "BRIDGE_VI_EN" | "EN";
            /** @enum {string} */
            mode: "CONNECT_RESPOND" | "LOOK_IMITATE" | "FIND_BRING" | "LINK_COMBINE" | "COMPARE_CLASSIFY" | "STORY_ROLEPLAY" | "ROUTINE_SELFCARE" | "CONTEXTUAL_BILINGUAL";
            /** @enum {string} */
            offline_fallback?: "LOCAL_EPISODE" | "STATIC_SEQUENCE" | "CAREGIVER_PROMPT_ONLY";
            physical_cards: string[];
            primary_target: string;
            secondary_target?: string | null;
            session_plan_id: string;
            /** @enum {string} */
            stop_rule: "AFTER_ONE_INTERACTION" | "AFTER_ONE_EXPANSION_OR_DISENGAGEMENT" | "CAREGIVER_DECIDES";
        };
        twin_manifest: components["schemas"]["twin-manifest.schema"];
        /** DigitalPhysicalTwinManifest */
        "twin-manifest.schema": {
            card_master_id: string;
            /** @enum {string} */
            compatibility_status: "COMPATIBLE" | "COMPATIBLE_WITH_NOTICE" | "BREAKING_NEW_EDITION_REQUIRED";
            dynamic_episodes: string[];
            physical_editions: {
                compatible_release_range: string;
                edition: string;
                physical_card_id: string;
            }[];
            twin_manifest_id: string;
            /** Format: date-time */
            validated_at: string;
            validated_by: string;
            validation_report_asset_id?: string;
            version: string;
            visual_master_version: string;
        };
        visual_brief: components["schemas"]["visual-brief.schema"];
        /** VisualBrief */
        "visual-brief.schema": {
            age_bands?: ("0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS")[];
            card_master_id: string;
            composition: {
                aspect_ratio?: string;
                background: string;
                camera: string;
                pose: string;
                subject_count: number;
                viewing_angle: string;
            };
            forbidden_elements: string[];
            generation_policy: {
                budget_limit_usd: number;
                candidate_count: number;
                /** @enum {string} */
                provider_policy: "PRIMARY_ONLY" | "PRIMARY_WITH_FALLBACK" | "MANUAL_PROVIDER_SELECTION";
                /** @enum {string} */
                quality_tier: "DRAFT" | "STANDARD" | "MASTER";
            };
            purpose: ("DIGITAL_STATIC_VIEW" | "PHYSICAL_CARD_FRONT" | "VIDEO_REFERENCE" | "STORY_ILLUSTRATION" | "APP_THUMBNAIL")[];
            required_elements: string[];
            /** @enum {string} */
            status: "DRAFT" | "REVIEW_REQUIRED" | "APPROVED" | "STAGING" | "RELEASED" | "SUSPENDED" | "RETIRED";
            style_id: string;
            version: string;
            visual_brief_id: string;
        };
    };
    responses: never;
    parameters: {
        CorrelationId: string;
        IdempotencyKey: string;
    };
    requestBodies: never;
    headers: never;
    pathItems: never;
}
export type $defs = Record<string, never>;
export interface operations {
    resolveCardCombination: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    /** @enum {string} */
                    age_band: "0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS";
                    /** @enum {string} */
                    language_mode: "VI" | "BRIDGE_VI_EN" | "EN";
                    offline_release_id?: string | null;
                    physical_card_ids: string[];
                };
            };
        };
        responses: {
            /** @description Thành công */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        caregiver_prompt_vi?: string;
                        episode_id?: string | null;
                        fallback_type?: string;
                        /** @enum {string} */
                        resolution_type: "FACTUAL" | "CONTEXTUAL" | "IMAGINARY" | "UNRESOLVED" | "SAFETY_BLOCKED";
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    createCardMaster: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["card-master.schema"];
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["card-master.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    submitCardMasterReview: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                cardMasterId: string;
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    expected_version: number;
                };
            };
        };
        responses: {
            /** @description Thành công */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        status?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    listCatalog: {
        parameters: {
            query?: never;
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Thành công */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": Record<string, never>[];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    createChildProfile: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    /** @enum {string} */
                    age_band: "0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS";
                    /** Format: uuid */
                    family_id: string;
                    /** @enum {string} */
                    language_mode?: "VI" | "BRIDGE_VI_EN" | "EN";
                    nickname?: string;
                };
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        /** Format: uuid */
                        child_profile_id?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    getContentPackManifest: {
        parameters: {
            query?: never;
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                packId: string;
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Thành công */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["content-pack-manifest.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    generateDynamicEpisode: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                episodeId: string;
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    budget_limit_usd: number;
                    candidate_count: number;
                    motion_spec_id: string;
                    provider_policy?: string;
                };
            };
        };
        responses: {
            /** @description Thành công */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["generation-job.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    listEntitlements: {
        parameters: {
            query?: never;
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Thành công */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["entitlement.schema"][];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    createFamily: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    display_name: string;
                };
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        /** Format: uuid */
                        family_id?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    getGenerationJob: {
        parameters: {
            query?: never;
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                jobId: string;
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Thành công */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["generation-job.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    cancelGenerationJob: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                jobId: string;
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Thành công */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["generation-job.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    createOrder: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    /** Format: uuid */
                    buyer_account_id: string;
                    product_ids: string[];
                    /** Format: uuid */
                    shipping_address_id?: string;
                };
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        order_id?: string;
                        /** Format: uri */
                        payment_url?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    activatePack: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    /** Format: uuid */
                    account_id: string;
                    activation_code: string;
                };
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["entitlement.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    receivePayOSWebhook: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": Record<string, never>;
            };
        };
        responses: {
            /** @description Thành công */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        accepted?: boolean;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    buildPhysicalProof: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                editionId: string;
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    template_id: string;
                };
            };
        };
        responses: {
            /** @description Thành công */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        job_id?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    createPrivacyRequest: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    /** @enum {string} */
                    request_type: "ACCESS" | "RECTIFY" | "DELETE" | "RESTRICT" | "WITHDRAW_CONSENT";
                };
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        request_id?: string;
                        status?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    createRelease: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["release-manifest.schema"];
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["release-manifest.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    approveRelease: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                releaseId: string;
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    expected_version: number;
                };
            };
        };
        responses: {
            /** @description Thành công */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["release-manifest.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    publishRelease: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                releaseId: string;
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    approval_id: string;
                };
            };
        };
        responses: {
            /** @description Thành công */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["release-manifest.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    rollbackRelease: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                releaseId: string;
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    reason: string;
                    target_release_id: string;
                };
            };
        };
        responses: {
            /** @description Thành công */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        workflow_id?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    createReviewDecision: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["review-decision.schema"];
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["review-decision.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    createSession: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["session-plan.schema"];
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        session_id?: string;
                        state?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    appendSessionEvent: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                sessionId: string;
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["session-event.schema"];
            };
        };
        responses: {
            /** @description Thành công */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        accepted?: boolean;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    createSupportTicket: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    /** @enum {string} */
                    category: "TECHNICAL" | "CONTENT" | "PHYSICAL_DAMAGE" | "REPLACEMENT" | "REFUND" | "PRIVACY" | "SAFETY";
                    description: string;
                    subject_id?: string;
                };
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        status?: string;
                        ticket_id?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    createTopic: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": Record<string, never>;
            };
        };
        responses: {
            /** @description Thành công */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": Record<string, never>;
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    validateTwinManifest: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                twinId: string;
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    strict?: boolean;
                };
            };
        };
        responses: {
            /** @description Thành công */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        report_asset_id?: string;
                        status?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    generateVisualCandidates: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                visualBriefId: string;
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    budget_limit_usd: number;
                    candidate_count: number;
                    provider_policy: string;
                };
            };
        };
        responses: {
            /** @description Thành công */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["generation-job.schema"];
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
    buildVisualDerivatives: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                visualMasterId: string;
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    targets?: string[];
                };
            };
        };
        responses: {
            /** @description Thành công */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": {
                        job_id?: string;
                    };
                };
            };
            /** @description Yêu cầu không hợp lệ */
            400: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Chưa xác thực */
            401: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Không đủ quyền */
            403: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
            /** @description Xung đột phiên bản hoặc idempotency */
            409: {
                headers: {
                    [name: string]: unknown;
                };
                content?: never;
            };
        };
    };
}
