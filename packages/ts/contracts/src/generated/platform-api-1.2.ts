// DO NOT EDIT MANUALLY. Generated from contracts/openapi/platform-api-1.2.yaml by tools/scripts/generate.mjs.
export interface paths {
    "/v1/account-recovery/{recoveryId}/complete": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Complete verified account recovery */
        post: operations["completeAccountRecovery"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/auth/challenges": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Request a provider-neutral adult authentication challenge */
        post: operations["requestAdultAuthChallenge"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/auth/challenges/{challengeId}/verify": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Verify a purpose-bound adult authentication challenge */
        post: operations["verifyAdultAuthChallenge"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/auth/step-up-intents": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Create a purpose-bound recent-auth intent */
        post: operations["createStepUpIntent"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/break-glass/grants": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Request a scoped time-bound break-glass grant */
        post: operations["requestBreakGlassGrant"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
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
        /**
         * Tạo hồ sơ trẻ tối thiểu
         * @deprecated
         * @description Legacy create operation. New clients use /v1/families/{familyId}/child-profiles so language_mode is explicit.
         */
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
    "/v1/families/{familyId}": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Get an authorized Household projection */
        get: operations["getFamily"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        /** Update optional Household display settings */
        patch: operations["updateFamily"];
        trace?: never;
    };
    "/v1/families/{familyId}/child-profiles": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** List minimal ChildProfiles visible to the current adult */
        get: operations["listFamilyChildProfiles"];
        put?: never;
        /** Create a minimal dependent child profile */
        post: operations["createFamilyChildProfile"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/child-profiles/{childProfileId}": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Get an authorized minimal child profile */
        get: operations["getFamilyChildProfile"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        /** Update allowlisted child profile fields */
        patch: operations["updateFamilyChildProfile"];
        trace?: never;
    };
    "/v1/families/{familyId}/child-profiles/{childProfileId}/archive": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Archive a child profile without deleting audit/history */
        post: operations["archiveFamilyChildProfile"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/directory": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** List Household members and pending invitations for administration */
        get: operations["getFamilyDirectory"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/invites": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Invite one adult with explicit role and child scope */
        post: operations["createFamilyInvite"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/members": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** List the permitted membership projection */
        get: operations["listFamilyMembers"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/members/{memberId}": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        /** Change a non-owner membership role or child scope */
        patch: operations["updateFamilyMember"];
        trace?: never;
    };
    "/v1/families/{familyId}/members/{memberId}/revoke": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Revoke a non-owner membership */
        post: operations["revokeFamilyMember"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/ownership-transfers": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Initiate an ownership transfer for target acceptance */
        post: operations["initiateFamilyOwnershipTransfer"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/ownership-transfers/{transferId}/accept": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Accept and atomically commit an ownership transfer */
        post: operations["acceptFamilyOwnershipTransfer"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/shared-device-mode": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Read Shared Household Device Mode for one registered device */
        get: operations["getFamilySharedDeviceMode"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/shared-device-mode/disable": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Disable Shared Household Device Mode as the Household Owner */
        post: operations["disableFamilySharedDeviceMode"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/shared-device-mode/enable": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Enable Shared Household Device Mode as the Household Owner */
        post: operations["enableFamilySharedDeviceMode"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/shared-device-mode/enter-parent-mode": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Enter Parent Mode as the independently authenticated current adult */
        post: operations["enterFamilySharedDeviceParentMode"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/families/{familyId}/shared-device-mode/exit-parent-mode": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Lock Parent Mode and return to the shared surface */
        post: operations["exitFamilySharedDeviceParentMode"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/family-invites/{inviteId}": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Get a purpose-bound invitation preview */
        get: operations["getFamilyInvite"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/family-invites/{inviteId}/accept": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Accept a one-time family invitation */
        post: operations["acceptFamilyInvite"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/family-invites/{inviteId}/decline": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Decline a one-time family invitation */
        post: operations["declineFamilyInvite"];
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
    "/v1/me": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Get the current adult account projection */
        get: operations["getCurrentAdult"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/authentication-factors": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Add an approved authentication factor */
        post: operations["addAuthenticationFactor"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/devices": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** List minimal metadata for the current adult devices */
        get: operations["listCurrentAdultDevices"];
        put?: never;
        /** Register or trust the current installation */
        post: operations["registerCurrentAdultDevice"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/devices/{deviceId}/revoke": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Revoke a device and its refresh/offline authorization paths */
        post: operations["revokeCurrentAdultDevice"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/families": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** List Households visible to the current adult */
        get: operations["listCurrentAdultFamilies"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/permissions": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Get effective Identity/Household command permissions */
        get: operations["getCurrentPermissions"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/preferences": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Read synchronized adult-account application preferences */
        get: operations["getCurrentAdultPreferences"];
        put?: never;
        /** Save synchronized adult-account application preferences */
        post: operations["saveCurrentAdultPreferences"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/security-alerts/{alertId}": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** Read one in-app new-device security alert */
        get: operations["getCurrentAdultSecurityAlert"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/security-alerts/{alertId}/acknowledge": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Mark an in-app security alert as seen */
        post: operations["acknowledgeCurrentAdultSecurityAlert"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/sessions": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        /** List sessions for the current adult */
        get: operations["listCurrentAdultSessions"];
        put?: never;
        post?: never;
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/sessions/{sessionId}/revoke": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Revoke another session */
        post: operations["revokeCurrentAdultSession"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/sessions/current/revoke": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** End the current session */
        post: operations["revokeCurrentSession"];
        delete?: never;
        options?: never;
        head?: never;
        patch?: never;
        trace?: never;
    };
    "/v1/me/sessions/revoke-all": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Revoke all refresh paths for the current adult */
        post: operations["revokeAllCurrentAdultSessions"];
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
    "/v1/support/owner-recovery-cases": {
        parameters: {
            query?: never;
            header?: never;
            path?: never;
            cookie?: never;
        };
        get?: never;
        put?: never;
        /** Open a verified lost-owner recovery case; Support cannot execute transfer */
        post: operations["createOwnerRecoveryCase"];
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
        AccountPreferences: {
            /** @enum {string} */
            access: "MANAGE" | "READ_ONLY";
            captions: boolean;
            data_saver: boolean;
            /** @enum {string} */
            language: "VI" | "EN";
            reduce_motion: boolean;
            /** @enum {string} */
            text_size: "STANDARD" | "LARGE";
            version: number;
        };
        AdultMe: {
            /** Format: uuid */
            account_id: string;
            authorization_version: number;
            display_name?: string | null;
            locale?: string;
            /** @enum {string} */
            status: "ACTIVE" | "SUSPENDED" | "CLOSED";
            version: number;
        };
        AdultSession: {
            authorization_version: number;
            /** Format: uuid */
            device_id?: string | null;
            /** Format: date-time */
            expires_at: string;
            /** Format: date-time */
            issued_at: string;
            /** Format: date-time */
            last_seen_at?: string | null;
            /** Format: uuid */
            session_id: string;
            /** @enum {string} */
            state: "ACTIVE" | "REVOKED" | "EXPIRED";
            version: number;
        };
        AuthChallengeAcknowledgement: {
            /** @constant */
            accepted: true;
            /** Format: uuid */
            challenge_id: string;
            /** Format: date-time */
            expires_at: string;
        };
        AuthChallengeRequest: {
            /** @enum {string} */
            method: "PASSKEY" | "EMAIL_OTP";
            /** @enum {string} */
            purpose: "REGISTER" | "LOGIN" | "RECOVERY" | "STEP_UP";
            subject: string;
        };
        AuthChallengeVerification: {
            proof: string;
            /** @description Required by email OTP providers and matched to the requested challenge. */
            subject?: string;
        };
        AuthSessionResult: {
            /** @description Opaque Core API credential returned only when a new session is issued. */
            access_token?: string;
            /** Format: uuid */
            account_id: string;
            authorization_version: number;
            /** Format: date-time */
            expires_at?: string;
            /** Format: uuid */
            session_id: string;
        };
        BreakGlassGrant: {
            /** Format: uuid */
            approver_id?: string | null;
            /** Format: date-time */
            expires_at: string;
            /** Format: uuid */
            grant_id: string;
            /** Format: uuid */
            requester_id: string;
            scope: {
                command_id: string;
                resource_id: string;
                resource_type: string;
            };
            /** @enum {string} */
            state: "PENDING_APPROVAL" | "ACTIVE" | "EXPIRED" | "REVOKED";
        };
        BreakGlassGrantRequest: {
            command_id: string;
            reason: string;
            requested_minutes: number;
            resource_id: string;
            resource_type: string;
            /** Format: uuid */
            ticket_id: string;
        };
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
        ChildProfile: {
            /** @enum {string} */
            age_band: "0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS";
            /** Format: uuid */
            child_profile_id: string;
            /** Format: uuid */
            family_id: string;
            /** @enum {string} */
            language_mode: "VI" | "BRIDGE_VI_EN" | "EN";
            nickname?: string | null;
            /** @enum {string} */
            status: "ACTIVE" | "ARCHIVED";
            version: number;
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
        CreateChildProfileRequest: {
            /** @enum {string} */
            age_band: "0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS";
            /** @enum {string} */
            language_mode: "VI" | "BRIDGE_VI_EN" | "EN";
            nickname?: string | null;
        };
        CreateFamilyInviteRequest: {
            child_profile_ids: string[];
            expires_in_hours: number;
            recipient: string;
            /** @enum {string} */
            requested_role: "FAMILY_ADMIN" | "CAREGIVER";
            /** Format: uuid */
            step_up_intent_id?: string;
        };
        Device: {
            app_version?: string;
            authorization_version: number;
            /** Format: uuid */
            device_id: string;
            display_name?: string | null;
            /** Format: date-time */
            last_seen_at?: string | null;
            /** @enum {string} */
            platform: "IOS" | "ANDROID" | "WEB";
            /** @enum {string} */
            trust_state: "UNTRUSTED" | "TRUST_PENDING" | "TRUSTED" | "REVOKED";
            version: number;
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
        Error: {
            /** @enum {string} */
            code: "AUTH_ACCOUNT_CONFLICT" | "AUTH_INVALID_CREDENTIALS" | "AUTH_OTP_EXPIRED" | "AUTH_OTP_REPLAYED" | "AUTH_RECENT_LOGIN_REQUIRED" | "AUTH_RECOVERY_CONFLICT" | "AUDIT_WRITE_FAILED" | "CHILD_PROFILE_MINIMUM_DATA" | "DEVICE_ALREADY_REVOKED" | "DEVICE_LIMIT_REACHED" | "FAMILY_ACCESS_DENIED" | "FAMILY_CHILD_SCOPE_INVALID" | "FAMILY_INVITE_ALREADY_USED" | "FAMILY_INVITE_EXPIRED" | "FAMILY_INVITE_REVOKED" | "FAMILY_LAST_OWNER_REQUIRED" | "FAMILY_MEMBER_LIMIT" | "IDEMPOTENCY_KEY_REUSED" | "RATE_LIMITED" | "RESOURCE_NOT_FOUND" | "SECURITY_ALERT_ALREADY_ACKNOWLEDGED" | "SERVICE_PERMISSION_DENIED" | "SESSION_ALREADY_REVOKED" | "SESSION_REVOKED" | "SHARED_DEVICE_MODE_DISABLED" | "SHARED_DEVICE_MODE_POLICY_DENIED" | "SHARED_DEVICE_NO_ELIGIBLE_ADULT" | "SHARED_DEVICE_STATE_CONFLICT" | "STALE_RESOURCE_VERSION";
            /** Format: uuid */
            correlation_id: string;
            current_version?: number;
            message: string;
            retry_after_seconds?: number;
        };
        Family: {
            authorization_version: number;
            display_name?: string | null;
            /** Format: uuid */
            family_id: string;
            /** Format: uuid */
            owner_account_id: string;
            /** @enum {string} */
            role: "ACCOUNT_OWNER" | "FAMILY_ADMIN" | "CAREGIVER";
            version: number;
        };
        FamilyDirectory: {
            can_invite: boolean;
            /** Format: uuid */
            family_id: string;
            members: components["schemas"]["FamilyMember"][];
            pending_invitations: components["schemas"]["FamilyInvite"][];
        };
        FamilyInvite: {
            child_profile_ids?: string[];
            /** Format: date-time */
            expires_at: string;
            /** Format: uuid */
            family_id: string;
            /** Format: uuid */
            invite_id: string;
            masked_recipient?: string | null;
            /** @enum {string} */
            requested_role: "FAMILY_ADMIN" | "CAREGIVER";
            /** @enum {string} */
            state: "PENDING" | "ACCEPTED" | "DECLINED" | "REVOKED" | "EXPIRED";
            version: number;
        };
        FamilyMember: {
            /** Format: uuid */
            account_id: string;
            authorization_version: number;
            child_profile_ids?: string[];
            display_name?: string | null;
            /** Format: uuid */
            family_id: string;
            /** Format: uuid */
            member_id: string;
            /** @enum {string} */
            role: "ACCOUNT_OWNER" | "FAMILY_ADMIN" | "CAREGIVER";
            /** @enum {string} */
            status: "ACTIVE" | "REVOKED";
            version: number;
        };
        FamilySummary: {
            authorization_version: number;
            display_name?: string | null;
            /** Format: uuid */
            family_id: string;
            /** @enum {string} */
            role: "ACCOUNT_OWNER" | "FAMILY_ADMIN" | "CAREGIVER";
            version: number;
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
        OwnershipTransfer: {
            /** Format: date-time */
            expires_at: string;
            /** Format: uuid */
            family_id: string;
            /** Format: uuid */
            source_account_id: string;
            /** @enum {string} */
            state: "PENDING" | "ACCEPTED" | "CANCELLED" | "EXPIRED";
            /** Format: uuid */
            target_account_id: string;
            /** Format: uuid */
            transfer_id: string;
            version: number;
        };
        OwnershipTransferRequest: {
            expected_family_version: number;
            /** Format: uuid */
            step_up_intent_id: string;
            /** Format: uuid */
            target_account_id: string;
        };
        PermissionProjection: {
            permissions: {
                command_id: string;
                /** @enum {string} */
                decision: "ALLOW" | "LIMITED" | "DENY";
                guard?: string;
            }[];
            /** @constant */
            policy_version: "IH-SEC-1.0.0";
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
        RegisterDeviceRequest: {
            app_version: string;
            display_name?: string | null;
            installation_reference: string;
            /** Format: uuid */
            integrity_result_reference?: string | null;
            /** @enum {string} */
            platform: "IOS" | "ANDROID" | "WEB";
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
        RevokeRequest: {
            expected_authorization_version: number;
            reason_code: string;
            /** Format: uuid */
            step_up_intent_id?: string;
        };
        SaveAccountPreferencesRequest: {
            captions: boolean;
            data_saver: boolean;
            expected_version: number;
            /** @enum {string} */
            language: "VI" | "EN";
            reduce_motion: boolean;
            /** @enum {string} */
            text_size: "STANDARD" | "LARGE";
        };
        SecurityAlert: {
            /** @enum {string} */
            access: "MANAGE" | "READ_ONLY";
            /** Format: uuid */
            alert_id: string;
            /** @constant */
            alert_type: "NEW_DEVICE";
            /** @constant */
            channel: "IN_APP";
            /** Format: uuid */
            device_id: string;
            /** @enum {string} */
            device_platform: "IOS" | "ANDROID" | "WEB";
            /** Format: date-time */
            observed_at: string;
            /** Format: date-time */
            occurred_at: string;
            /** Format: date-time */
            seen_at?: string | null;
            /** @enum {string} */
            status: "UNREAD" | "ACKNOWLEDGED" | "RESOLVED" | "EXPIRED";
            version: number;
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
        SharedDeviceMode: {
            /** @enum {string} */
            access: "CONFIGURE" | "USE" | "READ_ONLY";
            authorization_version: number;
            /** Format: uuid */
            device_id: string;
            /** Format: uuid */
            family_id: string;
            /** Format: uuid */
            mode_id: string;
            offline_authorization?: null | {
                /** Format: date-time */
                expires_at: string;
                token: string;
            };
            /** @constant */
            parent_inactivity_seconds: 300;
            /** Format: date-time */
            parent_mode_expires_at?: string | null;
            /** @enum {string} */
            state: "ADULT_READY" | "PARENT_MODE" | "DISABLED" | "REVOKED";
            version: number;
        };
        SharedDeviceModeCommand: {
            /** Format: uuid */
            device_id: string;
            expected_version: number;
            /** Format: uuid */
            step_up_intent_id?: string;
        };
        StepUpIntent: {
            /** Format: date-time */
            expires_at: string;
            methods: ("PASSKEY" | "EMAIL_OTP")[];
            purpose: string;
            /** Format: uuid */
            step_up_intent_id: string;
        };
        StepUpIntentRequest: {
            /** @enum {string} */
            purpose: "RECOVERY" | "FACTOR_CHANGE" | "OWNER_TRANSFER" | "REVOKE_ALL" | "MEMBER_CHANGE" | "CHILD_ARCHIVE" | "DEVICE_REVOKE" | "SESSION_REVOKE" | "SHARED_DEVICE_DISABLE";
            return_intent: string;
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
        UpdateChildProfileRequest: {
            /** @enum {string} */
            age_band: "0_5_MONTHS" | "6_11_MONTHS" | "12_17_MONTHS" | "18_23_MONTHS" | "24_35_MONTHS" | "36_47_MONTHS" | "48_59_MONTHS";
            expected_version: number;
            /** @enum {string} */
            language_mode: "VI" | "BRIDGE_VI_EN" | "EN";
            nickname?: string | null;
        };
        UpdateFamilyMemberRequest: {
            child_profile_ids: string[];
            expected_version: number;
            /** @enum {string} */
            role: "FAMILY_ADMIN" | "CAREGIVER";
            /** Format: uuid */
            step_up_intent_id?: string;
        };
        UpdateFamilyRequest: {
            display_name?: string | null;
            expected_version: number;
        };
        VersionedCommandResult: {
            authorization_version: number;
            /** Format: uuid */
            resource_id: string;
            version: number;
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
    responses: {
        /** @description Idempotency resource version state or quota conflict */
        Conflict: {
            headers: {
                [name: string]: unknown;
            };
            content: {
                "application/json": components["schemas"]["Error"];
            };
        };
        /** @description Authenticated actor is not authorized for the resource command */
        Forbidden: {
            headers: {
                [name: string]: unknown;
            };
            content: {
                "application/json": components["schemas"]["Error"];
            };
        };
        /** @description Purpose-bound resource is expired revoked or terminal */
        Gone: {
            headers: {
                [name: string]: unknown;
            };
            content: {
                "application/json": components["schemas"]["Error"];
            };
        };
        /** @description The resource is unavailable in the caller's authorized scope */
        NotFound: {
            headers: {
                [name: string]: unknown;
            };
            content: {
                "application/json": components["schemas"]["Error"];
            };
        };
        /** @description Rate policy denied the request */
        RateLimited: {
            headers: {
                [name: string]: unknown;
            };
            content: {
                "application/json": components["schemas"]["Error"];
            };
        };
        /** @description Authentication is missing invalid expired or revoked */
        Unauthorized: {
            headers: {
                [name: string]: unknown;
            };
            content: {
                "application/json": components["schemas"]["Error"];
            };
        };
        /** @description Request violates the minimal data allowlist */
        Unprocessable: {
            headers: {
                [name: string]: unknown;
            };
            content: {
                "application/json": components["schemas"]["Error"];
            };
        };
    };
    parameters: {
        AlertId: string;
        ChallengeId: string;
        ChildProfileId: string;
        CommandCorrelationId: string;
        CorrelationId: string;
        DeviceId: string;
        DeviceIdQuery: string;
        FamilyId: string;
        IdempotencyKey: string;
        InviteId: string;
        InviteProof: string;
        MemberId: string;
        RecoveryId: string;
        SessionId: string;
        TransferId: string;
    };
    requestBodies: never;
    headers: never;
    pathItems: never;
}
export type $defs = Record<string, never>;
export interface operations {
    completeAccountRecovery: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                recoveryId: components["parameters"]["RecoveryId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    expected_version: number;
                    /** Format: uuid */
                    verification_reference: string;
                };
            };
        };
        responses: {
            /** @description Recovery completed and affected sessions rotated */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["AuthSessionResult"];
                };
            };
            401: components["responses"]["Unauthorized"];
            409: components["responses"]["Conflict"];
            410: components["responses"]["Gone"];
        };
    };
    requestAdultAuthChallenge: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["AuthChallengeRequest"];
            };
        };
        responses: {
            /** @description Uniform acknowledgement; never confirms account existence */
            202: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["AuthChallengeAcknowledgement"];
                };
            };
            409: components["responses"]["Conflict"];
            429: components["responses"]["RateLimited"];
        };
    };
    verifyAdultAuthChallenge: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                challengeId: components["parameters"]["ChallengeId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["AuthChallengeVerification"];
            };
        };
        responses: {
            /** @description Challenge verified */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["AuthSessionResult"];
                };
            };
            401: components["responses"]["Unauthorized"];
            409: components["responses"]["Conflict"];
            410: components["responses"]["Gone"];
            429: components["responses"]["RateLimited"];
        };
    };
    createStepUpIntent: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["StepUpIntentRequest"];
            };
        };
        responses: {
            /** @description Step-up intent created */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["StepUpIntent"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    requestBreakGlassGrant: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["BreakGlassGrantRequest"];
            };
        };
        responses: {
            /** @description Pending grant; inactive until independent approval */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["BreakGlassGrant"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    resolveCardCombination: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    display_name?: string;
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
    getFamily: {
        parameters: {
            query?: never;
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Household projection */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["Family"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
        };
    };
    updateFamily: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["UpdateFamilyRequest"];
            };
        };
        responses: {
            /** @description Household updated */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["Family"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    listFamilyChildProfiles: {
        parameters: {
            query?: never;
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Minimal active ChildProfile collection filtered by server-side scope */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["ChildProfile"][];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
        };
    };
    createFamilyChildProfile: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["CreateChildProfileRequest"];
            };
        };
        responses: {
            /** @description Child profile created */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["ChildProfile"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
            422: components["responses"]["Unprocessable"];
        };
    };
    getFamilyChildProfile: {
        parameters: {
            query?: never;
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                childProfileId: components["parameters"]["ChildProfileId"];
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Minimal child profile */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["ChildProfile"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
        };
    };
    updateFamilyChildProfile: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                childProfileId: components["parameters"]["ChildProfileId"];
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["UpdateChildProfileRequest"];
            };
        };
        responses: {
            /** @description Child profile updated */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["ChildProfile"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
            422: components["responses"]["Unprocessable"];
        };
    };
    archiveFamilyChildProfile: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                childProfileId: components["parameters"]["ChildProfileId"];
                familyId: components["parameters"]["FamilyId"];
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
            /** @description Child profile archived */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["ChildProfile"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    getFamilyDirectory: {
        parameters: {
            query?: never;
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Minimal member and pending-invitation projection */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["FamilyDirectory"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
        };
    };
    createFamilyInvite: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["CreateFamilyInviteRequest"];
            };
        };
        responses: {
            /** @description Invite created; no membership has been granted */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["FamilyInvite"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    listFamilyMembers: {
        parameters: {
            query?: never;
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Family members */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["FamilyMember"][];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
        };
    };
    updateFamilyMember: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
                memberId: components["parameters"]["MemberId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["UpdateFamilyMemberRequest"];
            };
        };
        responses: {
            /** @description Membership updated */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["FamilyMember"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    revokeFamilyMember: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
                memberId: components["parameters"]["MemberId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["RevokeRequest"];
            };
        };
        responses: {
            /** @description Membership and related authorization revoked */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["VersionedCommandResult"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    initiateFamilyOwnershipTransfer: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["OwnershipTransferRequest"];
            };
        };
        responses: {
            /** @description Pending transfer created */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["OwnershipTransfer"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    acceptFamilyOwnershipTransfer: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
                transferId: components["parameters"]["TransferId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Ownership transferred */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["OwnershipTransfer"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
            410: components["responses"]["Gone"];
        };
    };
    getFamilySharedDeviceMode: {
        parameters: {
            query: {
                device_id: components["parameters"]["DeviceIdQuery"];
            };
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Current shared-mode projection */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["SharedDeviceMode"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            404: components["responses"]["NotFound"];
        };
    };
    disableFamilySharedDeviceMode: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["SharedDeviceModeCommand"] & {
                    /** Format: uuid */
                    step_up_intent_id: string;
                };
            };
        };
        responses: {
            /** @description Shared mode disabled */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["SharedDeviceMode"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    enableFamilySharedDeviceMode: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    /** Format: uuid */
                    device_id: string;
                };
            };
        };
        responses: {
            /** @description Shared mode enabled in adult-ready state */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["SharedDeviceMode"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    enterFamilySharedDeviceParentMode: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["SharedDeviceModeCommand"];
            };
        };
        responses: {
            /** @description Parent Mode entered until the server-provided expiry */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["SharedDeviceMode"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    exitFamilySharedDeviceParentMode: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                familyId: components["parameters"]["FamilyId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["SharedDeviceModeCommand"];
            };
        };
        responses: {
            /** @description Parent Mode locked */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["SharedDeviceMode"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    getFamilyInvite: {
        parameters: {
            query?: never;
            header: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
                "X-Invite-Proof": components["parameters"]["InviteProof"];
            };
            path: {
                inviteId: components["parameters"]["InviteId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Minimal invitation preview */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["FamilyInvite"];
                };
            };
            401: components["responses"]["Unauthorized"];
            410: components["responses"]["Gone"];
        };
    };
    acceptFamilyInvite: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
                "X-Invite-Proof": components["parameters"]["InviteProof"];
            };
            path: {
                inviteId: components["parameters"]["InviteId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Membership created atomically with invitation consumption */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["FamilyMember"];
                };
            };
            401: components["responses"]["Unauthorized"];
            409: components["responses"]["Conflict"];
            410: components["responses"]["Gone"];
        };
    };
    declineFamilyInvite: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
                "X-Invite-Proof": components["parameters"]["InviteProof"];
            };
            path: {
                inviteId: components["parameters"]["InviteId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Invitation declined */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["FamilyInvite"];
                };
            };
            401: components["responses"]["Unauthorized"];
            409: components["responses"]["Conflict"];
            410: components["responses"]["Gone"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
    getCurrentAdult: {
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
            /** @description Current adult projection */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["AdultMe"];
                };
            };
            401: components["responses"]["Unauthorized"];
        };
    };
    addAuthenticationFactor: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    expected_version: number;
                    /** @enum {string} */
                    factor_type: "PASSKEY" | "EMAIL_OTP";
                    /** Format: uuid */
                    step_up_intent_id: string;
                };
            };
        };
        responses: {
            /** @description Factor added */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["VersionedCommandResult"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    listCurrentAdultDevices: {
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
            /** @description Device projections */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["Device"][];
                };
            };
            401: components["responses"]["Unauthorized"];
        };
    };
    registerCurrentAdultDevice: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["RegisterDeviceRequest"];
            };
        };
        responses: {
            /** @description Device registered */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["Device"];
                };
            };
            401: components["responses"]["Unauthorized"];
            409: components["responses"]["Conflict"];
        };
    };
    revokeCurrentAdultDevice: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                deviceId: components["parameters"]["DeviceId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["RevokeRequest"];
            };
        };
        responses: {
            /** @description Device revoked or identical command replayed */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["VersionedCommandResult"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    listCurrentAdultFamilies: {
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
            /** @description Household summaries */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["FamilySummary"][];
                };
            };
            401: components["responses"]["Unauthorized"];
        };
    };
    getCurrentPermissions: {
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
            /** @description Effective permission projection */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["PermissionProjection"];
                };
            };
            401: components["responses"]["Unauthorized"];
        };
    };
    getCurrentAdultPreferences: {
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
            /** @description Account preferences */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["AccountPreferences"];
                };
            };
            401: components["responses"]["Unauthorized"];
        };
    };
    saveCurrentAdultPreferences: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["SaveAccountPreferencesRequest"];
            };
        };
        responses: {
            /** @description Committed account preferences */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["AccountPreferences"];
                };
            };
            401: components["responses"]["Unauthorized"];
            409: components["responses"]["Conflict"];
        };
    };
    getCurrentAdultSecurityAlert: {
        parameters: {
            query?: never;
            header?: {
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
            };
            path: {
                alertId: components["parameters"]["AlertId"];
            };
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Security alert projection */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["SecurityAlert"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            404: components["responses"]["NotFound"];
        };
    };
    acknowledgeCurrentAdultSecurityAlert: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                alertId: components["parameters"]["AlertId"];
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
            /** @description Committed acknowledgement */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["SecurityAlert"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    listCurrentAdultSessions: {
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
            /** @description Session projections */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["AdultSession"][];
                };
            };
            401: components["responses"]["Unauthorized"];
        };
    };
    revokeCurrentAdultSession: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path: {
                sessionId: components["parameters"]["SessionId"];
            };
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["RevokeRequest"];
            };
        };
        responses: {
            /** @description Session revoked or identical command replayed */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["VersionedCommandResult"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    revokeCurrentSession: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody?: never;
        responses: {
            /** @description Current session ended */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["VersionedCommandResult"];
                };
            };
            401: components["responses"]["Unauthorized"];
            409: components["responses"]["Conflict"];
        };
    };
    revokeAllCurrentAdultSessions: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": components["schemas"]["RevokeRequest"];
            };
        };
        responses: {
            /** @description Sessions revoked */
            200: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["VersionedCommandResult"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
            409: components["responses"]["Conflict"];
        };
    };
    createOrder: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
    createOwnerRecoveryCase: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
            };
            path?: never;
            cookie?: never;
        };
        requestBody: {
            content: {
                "application/json": {
                    evidence_references: string[];
                    /** Format: uuid */
                    family_id: string;
                    reason: string;
                };
            };
        };
        responses: {
            /** @description Case opened for dual approval */
            201: {
                headers: {
                    [name: string]: unknown;
                };
                content: {
                    "application/json": components["schemas"]["VersionedCommandResult"];
                };
            };
            401: components["responses"]["Unauthorized"];
            403: components["responses"]["Forbidden"];
        };
    };
    createSupportTicket: {
        parameters: {
            query?: never;
            header: {
                "Idempotency-Key": components["parameters"]["IdempotencyKey"];
                "X-Correlation-Id"?: components["parameters"]["CorrelationId"];
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
                "X-Correlation-ID": components["parameters"]["CommandCorrelationId"];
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
