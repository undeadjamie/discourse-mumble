import Component from "@glimmer/component";
import { service } from "@ember/service";
import { modifier as modifierFn } from "ember-modifier";
import DButton from "discourse/components/d-button";
import concatClass from "discourse/helpers/concat-class";
import icon from "discourse-common/helpers/d-icon";
import getURL from "discourse-common/lib/get-url";
import I18n from "discourse-i18n";
import Dropdown from "discourse/components/header/dropdown";
import DropdownMenu from "discourse/components/dropdown-menu";
import { action } from "@ember/object";
import { rerenderWidgets } from "../initializers/extend-for-mumble";
import { requestInitialData } from "../initializers/extend-for-mumble";

let addedEventHandler = false;

export default class MumbleHeaderIcon extends Component 
{
	@service currentUser;
	@service site;
	@service chatStateManager;
	@service router;

	constructor() 
	{
		super(...arguments);
		requestInitialData();
	}

	get title() 
	{
		return I18n.t("mumble.icon.title");
	}

	@action
	toggleMumbleMenu() 
	{
		this.mumbleVisible = !this.mumbleVisible;
		this.updateVisibility();
	}

	updateVisibility()
	{
		// I have no idea how to do this the discourse way >.<
		// (Future note if ever refactoring, maybe see: https://github.com/discourse/discourse/commit/cb37490db83401a39c52cdf4a2c3d0dbd980bee2#diff-f48eb8a74615a54d8185558cdda53f7b70ea7ec15a925fb0b26c8933697465db
		if (this.mumbleVisible)
		{
			document.getElementById("mumble-menu").style.display = 'block';
			document.getElementById("mumble-dropdown").firstElementChild.classList.add('active');

			if (!this.addedEventHandler)
			{
				$('body').click((e) => { this.focusOutHandler(e); });
				this.addedEventHandler = true;
			}

			rerenderWidgets(); // even if data isn't available, can at least render general info
		}
		else
		{
			document.getElementById("mumble-menu").style.display = 'none';
			document.getElementById("mumble-dropdown").firstElementChild.classList.remove('active');
		}
	}

	focusOutHandler(e)
	{
		// Did user click somewhere else?  If so, dismiss popup
		if (e.target.closest('#mumble-dropdown') == null &&
			e.target.closest('.mumble-menu-panel') == null)
		{
			this.mumbleVisible = false;
			this.updateVisibility();
		}
	}

	<template>
		<Dropdown
			@title="mumble.icon.title"
			@icon="microphone"
			@targetSelector=".mumble-menu-panel"
			@onClick={{this.toggleMumbleMenu}}
			@active={{this.mumbleVisible}}
			id="mumble-dropdown"
		/> 	
		<div class="mumble-menu glimmer-mumble-menu" aria-live="polite" ...attributes>
			<div class="menu-panel mumble-menu-panel drop-down" id='mumble-menu' data-max-width="500" style="display: none;">
				(Mumble server may be offline... this will refresh if it comes back online.)
			</div>
		</div>
	</template>
}
